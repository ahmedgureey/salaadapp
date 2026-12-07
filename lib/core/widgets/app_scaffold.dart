import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../l10n/l10n_ext.dart';

/// Standard screen frame: top app bar with back navigation (automatic when a
/// previous route exists) and an optional settings shortcut.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showSettings = false,
    this.bottomBar,
    this.actions = const <Widget>[],
  });

  final String title;
  final Widget body;
  final bool showSettings;
  final Widget? bottomBar;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        actions: <Widget>[...actions, if (showSettings) const SettingsButton()],
      ),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.settingsTitle,
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => context.push(Routes.settings),
    );
  }
}
