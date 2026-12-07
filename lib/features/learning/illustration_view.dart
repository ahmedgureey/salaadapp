import 'package:flutter/material.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';

/// Frame for a large instructional illustration (FR-LRN-01/02).
///
/// Rules enforced here:
/// * Illustrations are NEVER mirrored in RTL (FR-LRN-14). This widget applies
///   no transform; [child] is placed inside an LTR [Directionality] so that
///   any directional arrows drawn in it keep their real-world meaning.
/// * When no approved illustration exists, a neutral placeholder with no
///   human figure and no depiction of worship is shown (FR-LRN-15).
class IllustrationView extends StatelessWidget {
  const IllustrationView({
    super.key,
    this.child,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.maxHeight,
  });

  /// Approved artwork. `null` shows the neutral placeholder.
  final Widget? child;

  /// Description of the illustration including movement arrows.
  final String semanticLabel;
  final double aspectRatio;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final AppSemanticColors x = AppSemanticColors.of(context);
    final TextDirection uiDirection = Directionality.of(context);
    Widget frame = AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: x.illustrationBackground,
          borderRadius: AppRadius.lgAll,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.lgAll,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: child ?? PendingIllustration(textDirection: uiDirection),
          ),
        ),
      ),
    );
    if (maxHeight != null) {
      frame = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight!),
        // heightFactor 1: take only the artwork height, no empty band.
        child: Center(heightFactor: 1, child: frame),
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: frame,
    );
  }
}

/// Neutral "illustration in preparation" panel. Deliberately abstract: an
/// image icon and a short note, nothing that depicts a person or an act.
class PendingIllustration extends StatelessWidget {
  const PendingIllustration({super.key, required this.textDirection});

  /// Direction for the placeholder text (the UI direction, not the
  /// artwork direction).
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    final l = context.l10n;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool roomy = c.maxHeight > 150;
        return Center(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Directionality(
              textDirection: textDirection,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.image_outlined,
                    size: roomy ? 56 : 32,
                    color: s.outline,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l.illustrationPending,
                    style: t.titleSmall?.copyWith(color: s.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  if (roomy) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l.illustrationPendingNote,
                      style: t.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
