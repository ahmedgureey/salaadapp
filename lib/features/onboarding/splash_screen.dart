import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';

/// S01: brief brand moment, then Home or Language Selection (FR-ONB-01).
/// Preferences are already loaded in `main()`, so this only waits for a
/// short, calm fade.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const Duration displayTime = Duration(milliseconds: 1100);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _visible = true);
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      _timer = Timer(
        reduceMotion
            ? const Duration(milliseconds: 300)
            : SplashScreen.displayTime,
        _continue,
      );
    });
  }

  void _continue() {
    if (!mounted) return;
    final bool chosen = ref.read(settingsProvider).hasChosenLanguage;
    context.go(chosen ? Routes.home : Routes.language);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    final l = context.l10n;
    return Scaffold(
      backgroundColor: s.surface,
      body: SafeArea(
        child: Center(
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppDurations.slow,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const AppMark(size: 88),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l.appTitle,
                    style: t.headlineMedium?.copyWith(color: s.primary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l.appTagline,
                    style: t.bodyLarge?.copyWith(color: s.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple, non-figurative app mark: an emerald tile with a water-drop icon.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: s.primary,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(
          Icons.water_drop_outlined,
          size: size * 0.5,
          color: s.onPrimary,
        ),
      ),
    );
  }
}
