import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/l10n_ext.dart';
import '../core/widgets/states.dart';
import 'router/routes.dart';

/// Shown for unknown routes or unknown content ids; never a dead end.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: l.notFoundTitle,
        message: l.notFoundBody,
        actionLabel: l.goHome,
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}
