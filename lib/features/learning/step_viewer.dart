import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/badges.dart';
import 'arabic_text_block.dart';
import 'audio_controls.dart';
import 'illustration_view.dart';
import 'learning_models.dart';
import 'reference_section.dart';

/// An extra action on the completion page, e.g. "Next prayer".
class StepViewerAction {
  const StepViewerAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// The single reusable instructional learning screen for Wudu, Salah and
/// Sujud al-Sahw (Phase 2 §5). Visual hierarchy, top to bottom:
///
///  1. app bar with back navigation (+ slim progress bar)
///  2. step title and progress label
///  3-4. large illustration (arrows live inside the artwork)
///  5. classification badge
///  6. short explanation
///  7-8. Arabic text with translation, when present
///  9. audio controls, only when an approved recording exists
///  10. expandable references
///  11. fixed Previous / Next bar
class StepViewerScreen extends ConsumerStatefulWidget {
  const StepViewerScreen({
    super.key,
    required this.title,
    this.steps = const <LearningStep>[],
    this.initialIndex = 0,
    this.positionKey,
    this.routeForIndex,
    this.completionAction,
    this.stepCount,
    this.pageBuilder,
    this.onStepChanged,
    this.onAdvance,
    this.onFinish,
  }) : assert(
         pageBuilder == null || stepCount != null,
         'pageBuilder needs stepCount',
       );

  final String title;
  final List<LearningStep> steps;
  final int initialIndex;

  /// When set together with [routeForIndex], the current step is saved for
  /// "continue where you left off" (FR-HOME-02).
  final String? positionKey;
  final String Function(int index)? routeForIndex;
  final StepViewerAction? completionAction;

  /// Number of pages when [pageBuilder] is used instead of [steps].
  final int? stepCount;

  /// Custom page content (e.g. the Wudu module). The app bar, progress,
  /// swipe and Previous / Next bar stay shared.
  final IndexedWidgetBuilder? pageBuilder;

  /// Called whenever the visible step changes.
  final ValueChanged<int>? onStepChanged;

  /// Called when the learner presses Next (or Finish) on a step.
  final ValueChanged<int>? onAdvance;

  /// Replaces the built-in completion view, e.g. to open a completion screen.
  final VoidCallback? onFinish;

  @override
  ConsumerState<StepViewerScreen> createState() => _StepViewerScreenState();
}

class _StepViewerScreenState extends ConsumerState<StepViewerScreen> {
  late final PageController _controller;
  late int _index;
  bool _completed = false;

  int get _total => widget.stepCount ?? widget.steps.length;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, _total - 1);
    _controller = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) => _savePosition());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _savePosition() {
    final String? key = widget.positionKey;
    final String Function(int)? route = widget.routeForIndex;
    if (key == null || route == null || !mounted) return;
    ref
        .read(settingsProvider.notifier)
        .setLastPosition(LastPosition(route: route(_index), titleKey: key));
  }

  Duration get _animDuration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : AppDurations.medium;

  Future<void> _goTo(int index) async {
    if (index < 0 || index >= _total) return;
    if (_animDuration == Duration.zero) {
      _controller.jumpToPage(index);
    } else {
      await _controller.animateToPage(
        index,
        duration: _animDuration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() {
    if (widget.onFinish != null) {
      widget.onFinish!();
      return;
    }
    setState(() => _completed = true);
    if (widget.positionKey != null) {
      ref.read(settingsProvider.notifier).setLastPosition(null);
    }
  }

  void _restart() {
    setState(() {
      _completed = false;
      _index = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) _controller.jumpToPage(0);
      _savePosition();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bool isLast = _index == _total - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Semantics(
            label: l.stepProgress(_index + 1, _total),
            child: LinearProgressIndicator(
              value: _completed ? 1 : (_index + 1) / _total,
            ),
          ),
        ),
      ),
      body: _completed
          ? _CompletionView(
              onReviewAgain: _restart,
              extraAction: widget.completionAction,
            )
          : PageView.builder(
              controller: _controller,
              itemCount: _total,
              onPageChanged: (int i) {
                setState(() => _index = i);
                _savePosition();
                widget.onStepChanged?.call(i);
              },
              itemBuilder: (BuildContext context, int i) =>
                  widget.pageBuilder?.call(context, i) ??
                  _StepPage(step: widget.steps[i], index: i, total: _total),
            ),
      bottomNavigationBar: _completed
          ? null
          : _StepNavBar(
              canGoBack: _index > 0,
              isLast: isLast,
              onPrevious: () => _goTo(_index - 1),
              onNext: () {
                widget.onAdvance?.call(_index);
                if (isLast) {
                  _finish();
                } else {
                  _goTo(_index + 1);
                }
              },
            ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.step,
    required this.index,
    required this.total,
  });

  final LearningStep step;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;

    final Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          <String>[
            if (step.groupLabel != null) step.groupLabel!,
            l.stepProgress(index + 1, total),
          ].join(' · '),
          style: t.labelLarge?.copyWith(color: s.primary),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Semantics(
          header: true,
          child: Text(step.title, style: t.headlineSmall),
        ),
      ],
    );

    final List<Widget> details = <Widget>[
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ClassificationBadge(step.classification),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(step.explanation, style: t.bodyLarge),
      if (step.arabic != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        ArabicTextBlock(
          data: step.arabic!,
          // Hidden unless an approved recording exists (FR-AUD-03).
          footer: step.audioAvailable
              ? const AudioPlayerControls(controller: null)
              : null,
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      ReferenceSection(references: step.references),
      const SizedBox(height: AppSpacing.lg),
      const DevContentBanner(),
    ];

    return StepPageLayout(
      header: header,
      illustration: (double maxHeight) => IllustrationView(
        semanticLabel: step.illustrationLabel,
        maxHeight: maxHeight,
      ),
      details: details,
    );
  }
}

/// Shared page layout of the learning screen: header, large illustration,
/// then details. On wide screens the illustration sits on the start side and
/// the text on the end side.
class StepPageLayout extends StatelessWidget {
  const StepPageLayout({
    super.key,
    required this.header,
    required this.illustration,
    required this.details,
  });

  final Widget header;

  /// Builds the illustration area for the given maximum height.
  final Widget Function(double maxHeight) illustration;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool wide = c.maxWidth >= 720;
        const EdgeInsets pad = EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.lg,
        );
        if (wide) {
          return Padding(
            padding: pad,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      child: illustration(c.maxHeight - pad.vertical),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  flex: 6,
                  child: ListView(
                    children: <Widget>[
                      header,
                      const SizedBox(height: AppSpacing.md),
                      ...details,
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return ListView(
          padding: pad,
          children: <Widget>[
            header,
            const SizedBox(height: AppSpacing.md),
            // Primary visual element, capped so the text stays reachable.
            illustration(c.maxHeight * 0.48),
            const SizedBox(height: AppSpacing.md),
            ...details,
          ],
        );
      },
    );
  }
}

class _StepNavBar extends StatelessWidget {
  const _StepNavBar({
    required this.canGoBack,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
  });

  final bool canGoBack;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surface,
        border: Border(top: BorderSide(color: s.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canGoBack ? onPrevious : null,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(
                    l.previous,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onNext,
                  icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
                  iconAlignment: IconAlignment.end,
                  label: Text(
                    isLast ? l.finish : l.next,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  const _CompletionView({required this.onReviewAgain, this.extraAction});

  final VoidCallback onReviewAgain;
  final StepViewerAction? extraAction;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Icon(Icons.check_circle, size: 72, color: s.primary),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l.completeTitle,
                  style: t.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l.completeBody,
                  style: t.bodyLarge?.copyWith(color: s.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (extraAction != null) ...<Widget>[
                  FilledButton(
                    onPressed: extraAction!.onPressed,
                    child: Text(extraAction!.label),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l.backToOverview),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onReviewAgain,
                  child: Text(l.reviewAgain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
