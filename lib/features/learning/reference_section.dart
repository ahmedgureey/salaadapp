import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import 'learning_models.dart';

/// Expandable list of Islamic references (FR-LRN-07). Each entry opens the
/// Reference Details screen.
class ReferenceSection extends StatelessWidget {
  const ReferenceSection({
    super.key,
    required this.references,
    this.initiallyExpanded = false,
  });

  final List<ReferenceData> references;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    if (references.isEmpty) return const SizedBox.shrink();
    final ColorScheme s = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: s.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(
          '${l.referencesTitle} (${references.length})',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.xs),
        children: <Widget>[
          for (final ReferenceData r in references)
            ListTile(
              title: Text(r.title),
              trailing: const Icon(Icons.arrow_forward, size: 20),
              onTap: () => context.push(Routes.referenceDetail(r.id)),
            ),
        ],
      ),
    );
  }
}
