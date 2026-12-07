import 'package:flutter/material.dart';

import '../../features/learning/learning_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../theme/classification.dart';

/// DEVELOPMENT-ONLY sample content for Phase 2 (UI/UX).
///
/// Nothing in this file is religious content. Titles are numbered
/// placeholders ("Sample item 1"), every screen that shows them displays a
/// [DevContentBanner], and the Arabic sample is a neutral sentence meaning
/// "Arabic text awaiting scholars' review". Real content will replace this
/// file through the reviewed JSON pipeline (DATA_MODEL.md).
abstract final class DevContent {
  /// Neutral Arabic sentence with full diacritics, used to test RTL and
  /// diacritic rendering. Not a supplication, verse or hadith.
  static const String arabicSample =
      'نَصٌّ عَرَبِيٌّ بِانْتِظَارِ مُرَاجَعَةِ العُلَمَاءِ';

  static List<ReferenceData> references(AppLocalizations l, [int count = 2]) =>
      <ReferenceData>[
        for (int i = 1; i <= count; i++)
          ReferenceData(id: 'src.dev_$i', title: l.devReferenceTitle(i)),
      ];

  static ReferenceData? referenceById(AppLocalizations l, String id) {
    final RegExpMatch? m = RegExp(r'^src\.dev_(\d+)$').firstMatch(id);
    if (m == null) return null;
    final int n = int.parse(m.group(1)!);
    if (n < 1 || n > referenceCount) return null;
    return ReferenceData(id: id, title: l.devReferenceTitle(n));
  }

  static const int referenceCount = 6;

  static ArabicTextData arabic(AppLocalizations l) =>
      ArabicTextData(arabic: arabicSample, translation: l.devTranslation);

  /// Topic list items. [classification] is the category the screen is about
  /// (e.g. the Conditions screen lists conditions); it is not a ruling on
  /// any real act.
  static List<ContentItemData> items(
    AppLocalizations l,
    String prefix,
    Classification classification, {
    int count = 3,
    bool withArabic = false,
  }) => <ContentItemData>[
    for (int i = 1; i <= count; i++)
      ContentItemData(
        id: '$prefix.dev_$i',
        title: l.devItemTitle(i),
        body: l.devItemBody,
        classification: classification,
        arabic: withArabic && i == 1 ? arabic(l) : null,
        references: references(l, 1),
      ),
  ];

  /// Mistake items alternate the two verdict styles so both are visible.
  static List<ContentItemData> mistakes(AppLocalizations l, String prefix) =>
      <ContentItemData>[
        for (int i = 1; i <= 4; i++)
          ContentItemData(
            id: '$prefix.dev_$i',
            title: l.devItemTitle(i),
            body: l.devItemBody,
            classification: i.isOdd
                ? Classification.invalidatingMistake
                : Classification.correctableMistake,
            correction: l.devStepBody,
            references: references(l, 1),
          ),
      ];

  static List<ComparisonData> comparisons(AppLocalizations l, String prefix) =>
      <ComparisonData>[
        for (int i = 1; i <= 3; i++)
          ComparisonData(
            id: '$prefix.dev_$i',
            title: l.devComparisonTitle(i),
            correctCaption: l.devItemBody,
            incorrectCaption: l.devItemBody,
            explanation: l.devStepBody,
            consequence: l.devItemBody,
            verdict: i.isOdd
                ? Classification.invalidatingMistake
                : Classification.correctableMistake,
            references: references(l, 1),
          ),
      ];

  static ComparisonData? comparisonById(
    AppLocalizations l,
    String prefix,
    String id,
  ) {
    for (final ComparisonData c in comparisons(l, prefix)) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// A neutral step guide. Every step is classified [Classification.pending]
  /// because no ruling has been reviewed yet.
  static List<LearningStep> steps(
    AppLocalizations l,
    String prefix, {
    int count = 4,
    String? groupLabel,
    int startNumber = 1,
  }) => <LearningStep>[
    for (int i = 0; i < count; i++)
      LearningStep(
        id: '$prefix.dev_${startNumber + i}',
        title: l.devStepTitle(startNumber + i),
        explanation: l.devStepBody,
        classification: Classification.pending,
        illustrationLabel: l.illustrationPending,
        arabic: i == 1 ? arabic(l) : null,
        groupLabel: groupLabel,
        references: references(l, 2),
      ),
  ];
}

/// The five daily prayers. [devRakahCount] is development data shown with a
/// "must be reviewed" note (DATA_MODEL.md §6.8: rakahCount is
/// reviewer-entered).
enum Prayer {
  fajr(2, Icons.wb_twilight_outlined),
  dhuhr(4, Icons.wb_sunny_outlined),
  asr(4, Icons.wb_sunny_outlined),
  maghrib(3, Icons.wb_twilight),
  isha(4, Icons.nights_stay_outlined);

  const Prayer(this.devRakahCount, this.icon);

  final int devRakahCount;
  final IconData icon;

  String label(AppLocalizations l) => switch (this) {
    Prayer.fajr => l.prayerFajr,
    Prayer.dhuhr => l.prayerDhuhr,
    Prayer.asr => l.prayerAsr,
    Prayer.maghrib => l.prayerMaghrib,
    Prayer.isha => l.prayerIsha,
  };

  Prayer? get next {
    final int i = index + 1;
    return i < values.length ? values[i] : null;
  }

  static Prayer? fromName(String? name) {
    for (final Prayer p in values) {
      if (p.name == name) return p;
    }
    return null;
  }

  /// Steps for the whole prayer, grouped by rak'ah.
  List<LearningStep> devSteps(AppLocalizations l) {
    const int perRakah = 3;
    return <LearningStep>[
      for (int r = 1; r <= devRakahCount; r++)
        ...DevContent.steps(
          l,
          'salah.$name.r$r',
          count: perRakah,
          groupLabel: l.rakahLabel(r),
          startNumber: 1,
        ),
    ];
  }

  /// Index of the first step of rak'ah [rakah] (1-based) in [devSteps].
  static int firstStepOfRakah(int rakah) => (rakah - 1) * 3;
}
