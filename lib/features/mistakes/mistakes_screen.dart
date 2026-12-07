import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/widgets/cards.dart';
import '../learning/generic_screens.dart';

/// Home → "Khaladaadka": one place for Wudu and Salah mistakes and the
/// correct vs. incorrect comparisons. It links to the module screens rather
/// than duplicating them.
class MistakesHubScreen extends StatelessWidget {
  const MistakesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return HubScreen(
      title: l.mistakesTitle,
      intro: l.mistakesIntro,
      showSettings: false,
      cards: <Widget>[
        NavCard(
          icon: Icons.water_drop_outlined,
          title: l.wuduMistakes,
          emphasized: true,
          onTap: () => context.push(Routes.wuduMistakes),
        ),
        NavCard(
          icon: Icons.compare_outlined,
          title: '${l.wuduTitle} · ${l.wuduCompare}',
          onTap: () => context.push(Routes.wuduCompare),
        ),
        NavCard(
          icon: Icons.mosque_outlined,
          title: l.salahMistakes,
          emphasized: true,
          onTap: () => context.push(Routes.salahMistakes),
        ),
        NavCard(
          icon: Icons.compare_outlined,
          title: '${l.salahTitle} · ${l.salahCompare}',
          onTap: () => context.push(Routes.salahCompare),
        ),
      ],
    );
  }
}
