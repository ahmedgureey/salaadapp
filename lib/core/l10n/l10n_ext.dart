import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/classification.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension ClassificationLabel on Classification {
  String label(AppLocalizations l) => switch (this) {
    Classification.pillar => l.classPillar,
    Classification.obligatory => l.classObligatory,
    Classification.condition => l.classCondition,
    Classification.sunnahEmphasised => l.classSunnahEmphasised,
    Classification.sunnahAbad => l.classSunnahAbad,
    Classification.sunnahHayah => l.classSunnahHayah,
    Classification.sunnah => l.classSunnah,
    Classification.recommended => l.classRecommended,
    Classification.disliked => l.classDisliked,
    Classification.wuduNullifier => l.classWuduNullifier,
    Classification.salahInvalidator => l.classSalahInvalidator,
    Classification.invalidatingMistake => l.classInvalidatingMistake,
    Classification.correctableMistake => l.classCorrectableMistake,
    Classification.scholarlyDifference => l.classScholarlyDifference,
    Classification.pending => l.classPending,
  };
}
