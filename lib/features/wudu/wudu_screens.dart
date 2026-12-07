import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/generic_screens.dart';
import '../learning/learning_models.dart';
import '../learning/step_viewer.dart';

/// Wudu topic screens that use the shared topic template.
enum WuduTopic {
  intro('intro'),
  conditions('conditions'),
  obligatory('obligatory'),
  sunnah('sunnah'),
  mistakes('mistakes'),
  nullifiers('nullifiers');

  const WuduTopic(this.segment);

  final String segment;

  String title(AppLocalizations l) => switch (this) {
    WuduTopic.intro => l.wuduIntro,
    WuduTopic.conditions => l.wuduConditions,
    WuduTopic.obligatory => l.wuduObligatory,
    WuduTopic.sunnah => l.wuduSunnah,
    WuduTopic.mistakes => l.wuduMistakes,
    WuduTopic.nullifiers => l.wuduNullifiers,
  };

  List<ContentItemData> devItems(AppLocalizations l) {
    final String p = 'wudu.$segment';
    return switch (this) {
      WuduTopic.intro => DevContent.items(
        l,
        p,
        Classification.pending,
        count: 2,
      ),
      WuduTopic.conditions => DevContent.items(l, p, Classification.condition),
      WuduTopic.obligatory => DevContent.items(l, p, Classification.obligatory),
      WuduTopic.sunnah => DevContent.items(l, p, Classification.sunnah),
      WuduTopic.mistakes => DevContent.mistakes(l, p),
      WuduTopic.nullifiers => DevContent.items(
        l,
        p,
        Classification.wuduNullifier,
      ),
    };
  }
}

/// W00: Wudu overview hub.
class WuduHubScreen extends StatelessWidget {
  const WuduHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void push(String route) => context.push(route);
    return HubScreen(
      title: l.wuduTitle,
      intro: l.wuduHubIntro,
      cards: <Widget>[
        NavCard(
          icon: Icons.format_list_numbered,
          title: l.wuduGuide,
          emphasized: true,
          onTap: () => push(Routes.wuduGuide()),
        ),
        NavCard(
          icon: Icons.info_outline,
          title: l.wuduIntro,
          onTap: () => push(Routes.wuduIntro),
        ),
        NavCard(
          icon: Icons.rule,
          title: l.wuduConditions,
          onTap: () => push(Routes.wuduConditions),
        ),
        NavCard(
          icon: Icons.priority_high,
          title: l.wuduObligatory,
          onTap: () => push(Routes.wuduObligatory),
        ),
        NavCard(
          icon: Icons.star_outline,
          title: l.wuduSunnah,
          onTap: () => push(Routes.wuduSunnah),
        ),
        NavCard(
          icon: Icons.report_outlined,
          title: l.wuduMistakes,
          onTap: () => push(Routes.wuduMistakes),
        ),
        NavCard(
          icon: Icons.compare_outlined,
          title: l.wuduCompare,
          onTap: () => push(Routes.wuduCompare),
        ),
        NavCard(
          icon: Icons.block,
          title: l.wuduNullifiers,
          onTap: () => push(Routes.wuduNullifiers),
        ),
        NavCard(
          icon: Icons.auto_stories_outlined,
          title: l.wuduDua,
          onTap: () => push(Routes.wuduDua),
        ),
      ],
    );
  }
}

class WuduTopicScreen extends StatelessWidget {
  const WuduTopicScreen({super.key, required this.topic});

  final WuduTopic topic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TopicScreen(
      title: topic.title(l),
      intro: topic == WuduTopic.intro ? l.devIntroBody : null,
      items: topic.devItems(l),
    );
  }
}

/// W05: step-by-step Wudu on the shared learning screen.
class WuduGuideScreen extends StatelessWidget {
  const WuduGuideScreen({super.key, this.initialStep = 0});

  final int initialStep;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return StepViewerScreen(
      title: l.wuduGuide,
      steps: DevContent.steps(l, 'wudu.step', count: 5),
      initialIndex: initialStep,
      positionKey: 'wudu',
      routeForIndex: Routes.wuduGuide,
    );
  }
}

class WuduComparisonListScreen extends StatelessWidget {
  const WuduComparisonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ComparisonListScreen(
      title: l.wuduCompare,
      items: DevContent.comparisons(l, 'wudu.comparison'),
      detailRoute: Routes.wuduCompareDetail,
    );
  }
}

class WuduComparisonDetailScreen extends StatelessWidget {
  const WuduComparisonDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ComparisonDetailScreen(
    data: DevContent.comparisonById(context.l10n, 'wudu.comparison', id),
  );
}

/// W09: supplication after Wudu (placeholder Arabic only).
class WuduDuaScreen extends StatelessWidget {
  const WuduDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ArabicDetailScreen(
      title: l.wuduDua,
      arabic: DevContent.arabic(l),
      body: l.devItemBody,
      references: DevContent.references(l),
    );
  }
}
