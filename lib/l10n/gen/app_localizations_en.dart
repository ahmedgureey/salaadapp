// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Barosalaada';

  @override
  String get appTagline => 'Learn Wudu and Salah';

  @override
  String get madhhabLine => 'According to the Shafi\'i school';

  @override
  String get navHome => 'Home';

  @override
  String get navWudu => 'Wudu';

  @override
  String get navSalah => 'Salah';

  @override
  String get navTimes => 'Times';

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageSubtitle => 'You can change this later in Settings.';

  @override
  String get continueButton => 'Continue';

  @override
  String get homeGreeting => 'Assalamu alaykum';

  @override
  String get homeSubtitle => 'What would you like to learn today?';

  @override
  String get homeLearnWudu => 'Learn Wudu';

  @override
  String get homeLearnWuduDesc => 'Step by step';

  @override
  String get homeLearnSalah => 'Learn Salah';

  @override
  String get homeLearnSalahDesc => 'The five prayers';

  @override
  String get homePrayerTimes => 'Prayer Times';

  @override
  String get homePrayerTimesDesc => 'The natural signs';

  @override
  String get homeMistakes => 'Common Mistakes';

  @override
  String get homeMistakesDesc => 'In Wudu and Salah';

  @override
  String get homeReferences => 'References';

  @override
  String get homeReferencesDesc => 'Sources used';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeSettingsDesc => 'Language, look, text';

  @override
  String get homeContinue => 'Continue where you left off';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsAbout => 'About the app';

  @override
  String get settingsDesignGallery => 'Design system (development)';

  @override
  String get appearanceSystem => 'Follow system';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get textSizePreview => 'Preview';

  @override
  String get textSizeSample =>
      'This is sample text showing the size you chose.';

  @override
  String textSizePercent(int percent) {
    return '$percent%';
  }

  @override
  String get textSizeSmaller => 'Smaller text';

  @override
  String get textSizeLarger => 'Larger text';

  @override
  String get textSizeSystemNote =>
      'Your device\'s text size setting is also applied.';

  @override
  String get aboutPurpose =>
      'Barosalaada helps you learn Wudu, Salah and the prayer times according to the Shafi\'i school, without needing the internet.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutReviewTitle => 'Content review';

  @override
  String get aboutReviewBody =>
      'All religious content will be written and approved by qualified scholars. This development build contains no verified religious content.';

  @override
  String get aboutPrivacyTitle => 'Privacy';

  @override
  String get aboutPrivacyBody =>
      'No data leaves your device. The app does not use the internet.';

  @override
  String get aboutLicenses => 'Licences';

  @override
  String get devContentBanner =>
      'Sample content — development only. Not a religious ruling.';

  @override
  String devItemTitle(int number) {
    return 'Sample item $number';
  }

  @override
  String get devItemBody =>
      'The real text will be written by scholars and then reviewed.';

  @override
  String get devIntroBody =>
      'This introduction will be written by scholars. A short explanation will appear here.';

  @override
  String devStepTitle(int number) {
    return 'Sample step $number';
  }

  @override
  String get devStepBody =>
      'The explanation for this step is awaiting the scholars\' text.';

  @override
  String get devTranslation => 'Translation: awaiting review';

  @override
  String devReferenceTitle(int number) {
    return 'Sample reference $number';
  }

  @override
  String get devReferenceDetail =>
      'Book title, author, chapter and page will be entered by reviewers.';

  @override
  String devComparisonTitle(int number) {
    return 'Sample comparison $number';
  }

  @override
  String get devRakahNote =>
      'Rak\'ah count shown here is development data and must be reviewed.';

  @override
  String get illustrationPending => 'Illustration in preparation';

  @override
  String get illustrationPendingNote =>
      'A scholar-approved illustration will appear here.';

  @override
  String get classPillar => 'Pillar';

  @override
  String get classObligatory => 'Obligatory';

  @override
  String get classCondition => 'Condition';

  @override
  String get classSunnahEmphasised => 'Emphasised Sunnah';

  @override
  String get classSunnahAbad => 'Sunnah (ab\'ad)';

  @override
  String get classSunnah => 'Sunnah';

  @override
  String get classRecommended => 'Recommended';

  @override
  String get classDisliked => 'Disliked';

  @override
  String get classWuduNullifier => 'Breaks Wudu';

  @override
  String get classSalahInvalidator => 'Invalidates prayer';

  @override
  String get classInvalidatingMistake => 'Invalidating mistake';

  @override
  String get classCorrectableMistake => 'Correctable mistake';

  @override
  String get classScholarlyDifference => 'Scholarly difference';

  @override
  String get classPending => 'Awaiting review';

  @override
  String get wuduTitle => 'Wudu';

  @override
  String get wuduHubIntro => 'Learn Wudu in small parts.';

  @override
  String get wuduIntro => 'Introduction to Wudu';

  @override
  String get wuduConditions => 'Conditions of Wudu';

  @override
  String get wuduObligatory => 'Obligatory Acts of Wudu';

  @override
  String get wuduSunnah => 'Sunnah Acts of Wudu';

  @override
  String get wuduGuide => 'How to Perform Wudu';

  @override
  String get wuduMistakes => 'Common Wudu Mistakes';

  @override
  String get wuduCompare => 'Correct vs. incorrect';

  @override
  String get wuduNullifiers => 'Nullifiers of Wudu';

  @override
  String get wuduDua => 'Supplication After Wudu';

  @override
  String get salahTitle => 'Salah';

  @override
  String get salahHubIntro => 'Learn Salah and the five daily prayers.';

  @override
  String get salahIntro => 'Introduction to Salah';

  @override
  String get salahConditions => 'Conditions of Salah';

  @override
  String get salahPillars => 'Pillars of Salah';

  @override
  String get salahSunnah => 'Sunnah acts';

  @override
  String get salahPrayers => 'Choose a prayer';

  @override
  String get salahPrayersDesc => 'The five daily prayers';

  @override
  String get salahRecitations => 'Recitations and supplications';

  @override
  String get salahQunut => 'Qunut';

  @override
  String get salahMistakes => 'Common prayer mistakes';

  @override
  String get salahCompare => 'Correct vs. incorrect';

  @override
  String get salahNullifiers => 'Nullifiers of Salah';

  @override
  String get salahSahw => 'Sujud al-Sahw';

  @override
  String get salahSahwGuide => 'How to perform it';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String rakahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rak\'ahs',
      one: '1 rak\'ah',
    );
    return '$_temp0';
  }

  @override
  String rakahLabel(int number) {
    return 'Rak\'ah $number';
  }

  @override
  String get prayerStart => 'Start learning';

  @override
  String get prayerChooseRakah => 'Choose a rak\'ah';

  @override
  String get prayerTimeLink => 'Time of this prayer';

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get completeTitle => 'Well done!';

  @override
  String get completeBody => 'You have completed this lesson.';

  @override
  String get reviewAgain => 'Review again';

  @override
  String get backToOverview => 'Back to overview';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String get translationLabel => 'Translation';

  @override
  String get arabicLabel => 'Arabic text';

  @override
  String get referencesTitle => 'References';

  @override
  String get referencesSearch => 'Search references';

  @override
  String get referencesEmpty => 'No results';

  @override
  String get referenceDetailTitle => 'Reference details';

  @override
  String get referenceFieldSource => 'Source';

  @override
  String get referenceFieldAuthor => 'Author';

  @override
  String get referenceFieldLocation => 'Chapter and page';

  @override
  String get referenceFieldGrade => 'Hadith grading';

  @override
  String get referenceFieldStatus => 'Review status';

  @override
  String get pendingValue => 'Pending';

  @override
  String get openReference => 'Open reference';

  @override
  String get compareCorrect => 'Correct';

  @override
  String get compareIncorrect => 'Incorrect';

  @override
  String get compareExplanation => 'Explanation';

  @override
  String get compareConsequence => 'Religious consequence';

  @override
  String get audioPlay => 'Listen';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioReplay => 'Replay';

  @override
  String get audioLoading => 'Loading…';

  @override
  String get audioUnavailable => 'No verified recording yet';

  @override
  String get audioError => 'Audio could not be played';

  @override
  String get timesTitle => 'Prayer times';

  @override
  String get timesIntro =>
      'Learn the natural signs that mark each prayer time.';

  @override
  String get timesDisclaimer =>
      'This app teaches the signs only. Take the actual times from a trusted local timetable or your mosque.';

  @override
  String timeOf(String prayer) {
    return '$prayer time';
  }

  @override
  String get timeStart => 'Start of the time';

  @override
  String get timeEnd => 'End of the time';

  @override
  String get timeSegments => 'Parts of the time';

  @override
  String get timeSignsTitle => 'Signs in the sky';

  @override
  String get phaseNight => 'Night';

  @override
  String get phaseDawn => 'Dawn';

  @override
  String get phaseSunrise => 'Sunrise';

  @override
  String get phaseMidday => 'Midday';

  @override
  String get phaseAfternoon => 'Afternoon';

  @override
  String get phaseLateAfternoon => 'Late afternoon';

  @override
  String get phaseSunset => 'Sunset';

  @override
  String get phaseTwilight => 'Red twilight';

  @override
  String get phaseDarkNight => 'Full darkness';

  @override
  String get mistakesTitle => 'Common mistakes';

  @override
  String get mistakesIntro => 'Common mistakes in Wudu and Salah.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'This page may have moved.';

  @override
  String get goHome => 'Go to Home';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Try again';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyBody => 'Reviewed content will appear here.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get wuduModeEssential => 'Wudu: Obligatory acts';

  @override
  String get wuduModeComplete => 'Wudu: Obligatory and Sunnah';

  @override
  String get wuduModeHeading => 'Choose a learning mode';

  @override
  String get wuduStart => 'Start';

  @override
  String wuduContinueAt(int step) {
    return 'Continue at step $step';
  }

  @override
  String get wuduRestart => 'Restart';

  @override
  String get wuduRestarted =>
      'Progress for this mode was cleared. Your preferences are unchanged.';

  @override
  String get wuduStepsHeading => 'Steps';

  @override
  String wuduStepCount(int count) {
    return '$count steps';
  }

  @override
  String get wuduStepDone => 'Completed';

  @override
  String get wuduMinimumLabel => 'What is required (minimum)';

  @override
  String get wuduCompleteLabel => 'Complete form';

  @override
  String get wuduValidityLabel => 'Boundaries and validity';

  @override
  String get wuduMovementLabel => 'Movement';

  @override
  String illustrationChoice(int current, int total) {
    return 'Illustration $current of $total';
  }

  @override
  String get wuduCompleteTitle => 'You have completed the Wudu lesson';

  @override
  String get wuduCompleteDisclaimer =>
      'Completing this lesson is for learning only. It does not confirm that your actual wudu is valid.';

  @override
  String get wuduRepeatGuide => 'Repeat the Wudu guide';

  @override
  String get wuduGoToSalah => 'Go to Salah learning';

  @override
  String get contentPreviewBanner =>
      'AI-assisted draft, not checked or approved by scholars. Development only. Do not act on it without asking a scholar.';

  @override
  String get contentPendingTitle => 'Awaiting scholarly approval';

  @override
  String get contentPendingBody =>
      'This section opens once scholars have reviewed and approved the content.';

  @override
  String get locatorUnverified => 'Not verified (a reviewer must check it)';

  @override
  String get locatorVerified => 'Verified';

  @override
  String get referenceFieldQuote => 'Text';

  @override
  String get mistakeGroupAll => 'All';

  @override
  String get mistakeGroupInvalidating => 'Mistakes affecting validity';

  @override
  String get mistakeGroupCorrectable => 'Correctable mistakes';

  @override
  String get mistakeGroupSunnah => 'Departures from the sunnah';

  @override
  String get mistakeGroupDisliked => 'Disliked (makruh) practices';

  @override
  String get mistakeFilterLabel => 'Filter by type';

  @override
  String get mistakeCatIntention => 'Intention';

  @override
  String get mistakeCatHands => 'Washing the hands';

  @override
  String get mistakeCatFace => 'Washing the face';

  @override
  String get mistakeCatArms => 'Washing the arms';

  @override
  String get mistakeCatHead => 'Wiping the head';

  @override
  String get mistakeCatFeet => 'Washing the feet';

  @override
  String get mistakeCatSequence => 'Required sequence';

  @override
  String get mistakeCatBoundaries => 'Washing boundaries';

  @override
  String get mistakeCatWaterUsage => 'Water usage';

  @override
  String get mistakeCatWaterBlocking => 'Water-blocking substances';

  @override
  String get mistakeCatOther => 'Other common mistakes';

  @override
  String get comparisonCorrect => 'Correct';

  @override
  String get comparisonIncorrect => 'Incorrect';

  @override
  String get comparisonCaution => 'Caution';

  @override
  String get mistakeExplanation => 'What the mistake is';

  @override
  String get mistakeCorrectMethod => 'Correct method';

  @override
  String get mistakeIncorrectMethod => 'Incorrect method';

  @override
  String get mistakeEffect => 'Effect on wudu validity';

  @override
  String get mistakeCorrection => 'Required correction';

  @override
  String get mistakeRepeat => 'What must be repeated';

  @override
  String get mistakeIntentionality => 'On purpose, forgetting or not knowing';

  @override
  String get mistakeValidYes => 'The wudu remains valid';

  @override
  String get mistakeValidNo => 'The wudu is not valid';

  @override
  String get mistakeValidDepends => 'It depends on the situation';

  @override
  String get mistakePrevious => 'Previous mistake';

  @override
  String get mistakeNext => 'Next mistake';

  @override
  String mistakeCount(int current, int total) {
    return 'Mistake $current of $total';
  }

  @override
  String get relatedMistakes => 'Common mistakes at this step';

  @override
  String get wuduNonNullifiers => 'Things that do not break wudu';

  @override
  String get wuduDoubts => 'Doubt and certainty';

  @override
  String get wuduPrinciple => 'Legal maxim';

  @override
  String get nullifierConditions => 'Conditions';

  @override
  String get nullifierExceptions => 'Exceptions';

  @override
  String get nullifierExamples => 'Examples';

  @override
  String get wuduNullifiersMore => 'Related topics';

  @override
  String get classSunnahHayah => 'Sunnah (hay\'at)';

  @override
  String get salahHowTo => 'How to Pray';

  @override
  String get salahHowToDesc => 'The five prayers, rak\'ah by rak\'ah';

  @override
  String get salahMistakesPending =>
      'The common mistakes module opens in the next phase. Nothing is shown here yet.';

  @override
  String get salahRestarted =>
      'Progress for this prayer was cleared. Your preferences are unchanged.';

  @override
  String salahRakahStep(int rakah, int total, int step, int steps) {
    return 'Rak\'ah $rakah of $total · Step $step of $steps';
  }

  @override
  String get salahTumaninah => 'Tuma\'ninah (stillness) is required here';

  @override
  String get salahAloud => 'Recited aloud';

  @override
  String get salahSilent => 'Recited silently';

  @override
  String salahAloudIn(String list) {
    return 'Aloud in rak\'ah $list; silent in the others';
  }

  @override
  String get salahAllSilent => 'Silent in every rak\'ah';

  @override
  String get salahAllAloud => 'Aloud in every rak\'ah';

  @override
  String get salahOccurrenceLabel => 'At this point of the prayer';

  @override
  String get salahFigureHeading => 'Figure in the illustrations';

  @override
  String get salahMale => 'Man';

  @override
  String get salahFemale => 'Woman';

  @override
  String get salahFemaleArtPending =>
      'Illustrations of a woman have not been prepared yet. No other figure is shown in their place.';

  @override
  String get salahFemaleTextPending =>
      'Details specific to women in the Shafi\'i school are awaiting scholarly content.';

  @override
  String salahCompleteTitle(String prayer) {
    return 'You have completed the $prayer lesson';
  }

  @override
  String get salahCompleteDisclaimer =>
      'Completing this lesson is for learning only. It does not mean that an actual prayer was performed, or that a prayer you performed is valid.';

  @override
  String get salahRepeat => 'Repeat this lesson';

  @override
  String get salahChooseAnother => 'Choose another prayer';

  @override
  String get salahRakahsHeading => 'Rak\'ahs and steps';

  @override
  String get salahRecitationModeLabel => 'Recitation';

  @override
  String get salahDetailsLink => 'About this prayer';
}
