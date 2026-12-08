import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/audio/audio_playback.dart';
import '../../core/content/content_channel.dart';
import '../../core/content/content_models.dart';
import '../../core/content/preview/salah_draft_art.g.dart';
import '../../core/content/preview/wudu_draft_art.g.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../learning/arabic_text_block.dart';
import '../learning/audio_controls.dart';
import '../learning/illustration_view.dart';
import '../learning/learning_models.dart';
import 'data/wudu_repository.dart';

/// UI language code (so / en / ar) used to pick content text.
String langOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Waits for the Wudu bundle and shows loading, error and "awaiting
/// approval" states. [builder] runs only when there is content to show.
class WuduContentGate extends ConsumerWidget {
  const WuduContentGate({super.key, required this.builder, this.hasContent});

  final Widget Function(BuildContext context, WuduContent content) builder;

  /// Decides whether this screen has anything to show; defaults to
  /// "the bundle is not empty".
  final bool Function(WuduContent content)? hasContent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ref
        .watch(wuduContentProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace _) => ErrorState(
            title: l.errorTitle,
            actionLabel: l.retry,
            onAction: () => ref.invalidate(wuduContentProvider),
          ),
          data: (WuduContent c) {
            final bool ok = hasContent?.call(c) ?? !c.isEmpty;
            if (!ok) return const ContentPendingState();
            return builder(context, c);
          },
        );
  }
}

/// Shown in production while no approved content exists for a section.
class ContentPendingState extends StatelessWidget {
  const ContentPendingState({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EmptyState(
      icon: Icons.hourglass_empty,
      title: l.contentPendingTitle,
      message: l.contentPendingBody,
    );
  }
}

/// Banner on every screen that shows unapproved preview drafts.
class PreviewBanner extends StatelessWidget {
  const PreviewBanner({super.key, required this.content});

  final ContentLookup content;

  @override
  Widget build(BuildContext context) => content.isPreview
      ? DevContentBanner(message: context.l10n.contentPreviewBanner)
      : const SizedBox.shrink();
}

/// Citation ids -> rows for the expandable reference section.
List<ReferenceData> referencesOf(
  BuildContext context,
  ContentLookup content,
  List<String> citationIds,
) {
  final String lang = langOf(context);
  return <ReferenceData>[
    for (final Citation c in content.citationsOf(citationIds))
      ReferenceData(id: c.id, title: citationTitle(content, c, lang)),
  ];
}

String citationTitle(ContentLookup content, Citation c, String lang) {
  final String? source = content.source(c.sourceId)?.title.of(lang);
  final String loc = c.locatorLabel;
  if (source == null) return c.topic ?? c.id;
  return loc.isEmpty ? source : '$source · $loc';
}

/// The step's illustration(s) from the asset manifest.
///
/// Only approved, bundled artwork is drawn. Otherwise the neutral pending
/// placeholder appears; an unrelated image is never substituted. When a step
/// has several illustrations (e.g. right and left arm) small numbered
/// buttons switch between them.
class WuduIllustration extends StatefulWidget {
  const WuduIllustration({
    super.key,
    required this.assets,
    required this.fallbackLabel,
    required this.maxHeight,
  });

  final List<IllustrationAsset> assets;

  /// Accessible label when no manifest alt text exists.
  final String fallbackLabel;
  final double maxHeight;

  @override
  State<WuduIllustration> createState() => _WuduIllustrationState();
}

class _WuduIllustrationState extends State<WuduIllustration> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = langOf(context);
    final List<IllustrationAsset> assets = widget.assets;
    final int count = assets.length;
    final IllustrationAsset? a = count == 0
        ? null
        : assets[_selected.clamp(0, count - 1)];
    const double chooserHeight = kMinTouchTarget + AppSpacing.xs;
    final Widget view = IllustrationView(
      semanticLabel: a?.alt?.of(lang) ?? widget.fallbackLabel,
      maxHeight: count > 1
          ? (widget.maxHeight - chooserHeight).clamp(80, double.infinity)
          : widget.maxHeight,
      child: a == null
          ? null
          : a.displayable
          ? _artwork(a)
          : _previewDraft(a),
    );
    if (count <= 1) return view;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        view,
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (int i = 0; i < count; i++)
              Tooltip(
                message: l.illustrationChoice(i + 1, count),
                child: ChoiceChip(
                  label: Text('${i + 1}'),
                  selected: i == _selected,
                  onSelected: (_) => setState(() => _selected = i),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// DEVELOPMENT PREVIEW ONLY: a code-drawn, unapproved SVG draft for [a].
  /// The draft maps are const and only read behind [kContentPreview], so
  /// release builds tree-shake them and keep the placeholder.
  static Widget? _previewDraft(IllustrationAsset a) {
    if (!kContentPreview) return null;
    final String? svg = kWuduDraftSvg[a.assetId] ?? kSalahDraftSvg[a.assetId];
    if (svg == null) return null;
    return SvgPicture.string(
      svg,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          const PendingIllustration(textDirection: TextDirection.ltr),
    );
  }

  static Widget _artwork(IllustrationAsset a) {
    const Widget missing = PendingIllustration(
      textDirection: TextDirection.ltr,
    );
    if (a.format == 'svg') {
      return SvgPicture.asset(
        a.filePath,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => const SizedBox.shrink(),
        errorBuilder: (_, _, _) => missing,
      );
    }
    return Image.asset(
      a.filePath,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => missing,
    );
  }
}

/// Arabic recitation with translation, usage note and optional audio. The
/// audio controls appear only for an approved recording AND an available
/// engine; the controller is disposed with this widget, which stops
/// playback when the learner leaves the step.
class RecitationBlock extends ConsumerStatefulWidget {
  const RecitationBlock({
    super.key,
    required this.recitation,
    required this.content,
  });

  final Recitation recitation;
  final ContentLookup content;

  @override
  ConsumerState<RecitationBlock> createState() => _RecitationBlockState();
}

class _RecitationBlockState extends ConsumerState<RecitationBlock> {
  EngineAudioController? _audio;

  @override
  void initState() {
    super.initState();
    final AudioEntry? entry = widget.content.playableAudioFor(
      widget.recitation.id,
    );
    final AudioEngineFactory? factory = ref.read(audioEngineFactoryProvider);
    if (entry != null && factory != null) {
      _audio = EngineAudioController(
        assetPath: entry.filePath,
        engine: factory(),
        coordinator: ref.read(audioCoordinatorProvider),
      );
    }
  }

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final Recitation r = widget.recitation;
    final String? usage = r.usage?.of(lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(r.title.of(lang), style: t.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        ArabicTextBlock(
          data: ArabicTextData(
            arabic: r.arabic,
            translation: r.translation?.of(lang) ?? '',
          ),
          footer: _audio == null
              ? null
              : AudioPlayerControls(controller: _audio),
        ),
        if (usage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(usage, style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant)),
        ],
      ],
    );
  }
}
