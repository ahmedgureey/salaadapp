import 'package:flutter/widgets.dart';

import '../../core/theme/classification.dart';

/// A citation shown in the expandable reference section. In Phase 2 these
/// are development placeholders only; real citations come from the reviewed
/// source registry (DATA_MODEL.md §5).
@immutable
class ReferenceData {
  const ReferenceData({required this.id, required this.title});

  /// Stable id, e.g. `src.dev_1`. Used in the reference detail route.
  final String id;
  final String title;
}

/// Arabic text plus its translation (FR-LRN-04/05).
@immutable
class ArabicTextData {
  const ArabicTextData({required this.arabic, required this.translation});

  final String arabic;
  final String translation;
}

/// One page of the instructional learning screen.
@immutable
class LearningStep {
  const LearningStep({
    required this.id,
    required this.title,
    required this.explanation,
    required this.classification,
    required this.illustrationLabel,
    this.arabic,
    this.groupLabel,
    this.references = const <ReferenceData>[],
    this.audioAvailable = false,
  });

  final String id;
  final String title;
  final String explanation;
  final Classification classification;

  /// Accessible description of the illustration and its arrows.
  final String illustrationLabel;
  final ArabicTextData? arabic;

  /// Optional group heading, e.g. "Rak'ah 2".
  final String? groupLabel;
  final List<ReferenceData> references;

  /// True only when an approved recording exists (FR-AUD-03). Always false
  /// in Phase 2.
  final bool audioAvailable;
}

/// A labelled short note inside a content card.
@immutable
class ContentNote {
  const ContentNote({this.label, required this.body, this.icon});

  final String? label;
  final String body;
  final IconData? icon;
}

/// One card on a topic list screen (conditions, pillars, nullifiers, ...).
@immutable
class ContentItemData {
  const ContentItemData({
    required this.id,
    required this.title,
    required this.body,
    required this.classification,
    this.arabic,
    this.correction,
    this.references = const <ReferenceData>[],
    this.points = const <String>[],
    this.notes = const <ContentNote>[],
  });

  final String id;
  final String title;
  final String body;

  /// `null` for informational items, which carry no badge.
  final Classification? classification;

  /// Bulleted list under the body (e.g. the conditions of Wudu).
  final List<String> points;

  /// Labelled notes such as "minimum" vs "complete" or a scholarly difference.
  final List<ContentNote> notes;
  final ArabicTextData? arabic;

  /// For mistake items: how to correct it.
  final String? correction;
  final List<ReferenceData> references;
}

/// Data for the correct vs. incorrect comparison component.
@immutable
class ComparisonData {
  const ComparisonData({
    required this.id,
    required this.title,
    required this.correctCaption,
    required this.incorrectCaption,
    required this.explanation,
    required this.consequence,
    required this.verdict,
    this.references = const <ReferenceData>[],
  });

  final String id;
  final String title;
  final String correctCaption;
  final String incorrectCaption;
  final String explanation;
  final String consequence;

  /// [Classification.invalidatingMistake] or
  /// [Classification.correctableMistake].
  final Classification verdict;
  final List<ReferenceData> references;
}
