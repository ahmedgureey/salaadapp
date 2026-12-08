import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/not_found_screen.dart';
import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/states.dart';
import '../learning/learning_models.dart';
import '../salah/data/salah_repository.dart';
import '../wudu/data/wudu_repository.dart';

/// R01: Islamic References (placeholder sources only in Phase 2).
class ReferencesScreen extends StatefulWidget {
  const ReferencesScreen({super.key});

  @override
  State<ReferencesScreen> createState() => _ReferencesScreenState();
}

class _ReferencesScreenState extends State<ReferencesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<ReferenceData> all = DevContent.references(
      l,
      DevContent.referenceCount,
    );
    final String q = _query.trim().toLowerCase();
    final List<ReferenceData> shown = q.isEmpty
        ? all
        : all
              .where((ReferenceData r) => r.title.toLowerCase().contains(q))
              .toList();
    return AppScaffold(
      title: l.referencesTitle,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.referencesSearch,
              border: const OutlineInputBorder(borderRadius: AppRadius.mdAll),
            ),
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.md),
          if (shown.isEmpty)
            SizedBox(
              height: 240,
              child: EmptyState(
                icon: Icons.search_off,
                title: l.referencesEmpty,
              ),
            ),
          for (int i = 0; i < shown.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            NavCard(
              icon: Icons.menu_book_outlined,
              title: shown[i].title,
              subtitle: l.pendingValue,
              onTap: () => context.push(Routes.referenceDetail(shown[i].id)),
            ),
          ],
        ],
      ),
    );
  }
}

/// R01a / R02: reference details. Every field shows "Pending" until a
/// reviewer enters the real citation (no fabricated references).
class ReferenceDetailScreen extends ConsumerWidget {
  const ReferenceDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (id.startsWith('cit.')) {
      final WuduContent? wudu = ref.watch(wuduContentProvider).value;
      final SalahContent? salah = ref.watch(salahContentProvider).value;
      if (wudu == null || salah == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      // Wudu first, then Salah: the two bundles share citation ids.
      for (final ContentLookup content in <ContentLookup>[wudu, salah]) {
        if (content.citation(id) case final Citation c) {
          return CitationDetailView(content: content, citation: c);
        }
      }
      return const NotFoundScreen();
    }
    final ReferenceData? devRef = DevContent.referenceById(l, id);
    if (devRef == null) return const NotFoundScreen();
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final List<(String, String)> fields = <(String, String)>[
      (l.referenceFieldSource, l.pendingValue),
      (l.referenceFieldAuthor, l.pendingValue),
      (l.referenceFieldLocation, l.pendingValue),
      (l.referenceFieldGrade, l.pendingValue),
    ];
    return AppScaffold(
      title: l.referenceDetailTitle,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          Text(devRef.title, style: t.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(devRef.id, style: t.labelSmall),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < fields.length; i++) ...<Widget>[
                  if (i > 0) const Divider(),
                  ListTile(
                    title: Text(fields[i].$1, style: t.labelLarge),
                    subtitle: Text(fields[i].$2),
                  ),
                ],
                const Divider(),
                ListTile(
                  title: Text(l.referenceFieldStatus, style: t.labelLarge),
                  subtitle: const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.xs),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ClassificationBadge(Classification.pending),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l.devReferenceDetail,
            style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Details of a citation from the content bundle (Phase 5). Every field
/// comes from references/citations.json and sources.json; the verification
/// state is shown as stored (no locator is presented as verified unless a
/// reviewer marked it so).
class CitationDetailView extends StatelessWidget {
  const CitationDetailView({
    super.key,
    required this.content,
    required this.citation,
  });

  final ContentLookup content;
  final Citation citation;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = Localizations.localeOf(context).languageCode;
    final TextTheme t = Theme.of(context).textTheme;
    final SourceWork? source = content.source(citation.sourceId);
    final List<(String, String)> fields = <(String, String)>[
      (l.referenceFieldSource, source?.title.of(lang) ?? l.pendingValue),
      if (source?.author != null)
        (l.referenceFieldAuthor, source!.author!.of(lang)),
      (
        l.referenceFieldLocation,
        citation.locatorLabel.isEmpty ? l.pendingValue : citation.locatorLabel,
      ),
      if (citation.gradingClaim != null)
        (l.referenceFieldGrade, citation.gradingClaim!),
      (
        l.referenceFieldStatus,
        citation.locatorVerified ? l.locatorVerified : l.locatorUnverified,
      ),
    ];
    return AppScaffold(
      title: l.referenceDetailTitle,
      body: PageListView(
        children: <Widget>[
          if (content.isPreview)
            DevContentBanner(message: l.contentPreviewBanner),
          Text(source?.title.of(lang) ?? citation.id, style: t.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(citation.id, style: t.labelSmall),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < fields.length; i++) ...<Widget>[
                  if (i > 0) const Divider(),
                  ListTile(
                    title: Text(fields[i].$1, style: t.labelLarge),
                    subtitle: Text(fields[i].$2),
                  ),
                ],
              ],
            ),
          ),
          if (citation.quote != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(l.referenceFieldQuote, style: t.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text.rich(
                TextSpan(text: citation.quote, locale: const Locale('ar')),
                style: AppTypography.arabicRecitation(
                  Theme.of(context).colorScheme,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
