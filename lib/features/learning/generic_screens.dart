import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/not_found_screen.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import 'arabic_text_block.dart';
import 'comparison_view.dart';
import 'content_item_card.dart';
import 'learning_models.dart';
import 'reference_section.dart';

/// Topic template (SCREEN_FLOW.md §3.2): a scrolling list of content cards.
class TopicScreen extends StatelessWidget {
  const TopicScreen({
    super.key,
    required this.title,
    required this.items,
    this.intro,
    this.footer,
  });

  final String title;
  final String? intro;
  final List<ContentItemData> items;

  /// Optional widget after the list, e.g. a "start guide" button.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      body: PageListView(
        children: <Widget>[
          ContentItemList(items: items, intro: intro),
          if (footer != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Hub template (SCREEN_FLOW.md §3.1).
class HubScreen extends StatelessWidget {
  const HubScreen({
    super.key,
    required this.title,
    required this.intro,
    required this.cards,
    this.showSettings = true,
  });

  final String title;
  final String intro;
  final List<Widget> cards;
  final bool showSettings;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return AppScaffold(
      title: title,
      showSettings: showSettings,
      body: PageListView(
        children: <Widget>[
          Text(
            intro,
            style: t.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          NavCardGrid(children: cards),
        ],
      ),
    );
  }
}

/// Detail template for a supplication / recitation (e.g. Supplication after
/// Wudu, Qunut): illustration-free, Arabic first.
class ArabicDetailScreen extends StatelessWidget {
  const ArabicDetailScreen({
    super.key,
    required this.title,
    required this.arabic,
    required this.body,
    required this.references,
  });

  final String title;
  final ArabicTextData arabic;
  final String body;
  final List<ReferenceData> references;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          // Audio controls are omitted: no verified recording exists.
          ArabicTextBlock(data: arabic),
          const SizedBox(height: AppSpacing.lg),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          ReferenceSection(references: references),
        ],
      ),
    );
  }
}

/// List of correct vs. incorrect comparisons.
class ComparisonListScreen extends StatelessWidget {
  const ComparisonListScreen({
    super.key,
    required this.title,
    required this.items,
    required this.detailRoute,
  });

  final String title;
  final List<ComparisonData> items;
  final String Function(String id) detailRoute;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            NavCard(
              icon: Icons.compare_outlined,
              title: items[i].title,
              subtitle:
                  '${context.l10n.compareCorrect} · ${context.l10n.compareIncorrect}',
              onTap: () => context.push(detailRoute(items[i].id)),
            ),
          ],
        ],
      ),
    );
  }
}

class ComparisonDetailScreen extends StatelessWidget {
  const ComparisonDetailScreen({super.key, required this.data});

  /// `null` means the id was not found.
  final ComparisonData? data;

  @override
  Widget build(BuildContext context) {
    final ComparisonData? d = data;
    if (d == null) return const NotFoundScreen();
    return AppScaffold(
      title: d.title,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          ComparisonView(data: d),
        ],
      ),
    );
  }
}
