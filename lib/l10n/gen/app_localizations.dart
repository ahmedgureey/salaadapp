import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('so'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Barosalaada'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Learn Wudu and Salah'**
  String get appTagline;

  /// No description provided for @madhhabLine.
  ///
  /// In en, this message translates to:
  /// **'According to the Shafi\'i school'**
  String get madhhabLine;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWudu.
  ///
  /// In en, this message translates to:
  /// **'Wudu'**
  String get navWudu;

  /// No description provided for @navSalah.
  ///
  /// In en, this message translates to:
  /// **'Salah'**
  String get navSalah;

  /// No description provided for @navTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get navTimes;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languageSubtitle;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaykum'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn today?'**
  String get homeSubtitle;

  /// No description provided for @homeLearnWudu.
  ///
  /// In en, this message translates to:
  /// **'Learn Wudu'**
  String get homeLearnWudu;

  /// No description provided for @homeLearnWuduDesc.
  ///
  /// In en, this message translates to:
  /// **'Step by step'**
  String get homeLearnWuduDesc;

  /// No description provided for @homeLearnSalah.
  ///
  /// In en, this message translates to:
  /// **'Learn Salah'**
  String get homeLearnSalah;

  /// No description provided for @homeLearnSalahDesc.
  ///
  /// In en, this message translates to:
  /// **'The five prayers'**
  String get homeLearnSalahDesc;

  /// No description provided for @homePrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get homePrayerTimes;

  /// No description provided for @homePrayerTimesDesc.
  ///
  /// In en, this message translates to:
  /// **'The natural signs'**
  String get homePrayerTimesDesc;

  /// No description provided for @homeMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common Mistakes'**
  String get homeMistakes;

  /// No description provided for @homeMistakesDesc.
  ///
  /// In en, this message translates to:
  /// **'In Wudu and Salah'**
  String get homeMistakesDesc;

  /// No description provided for @homeReferences.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get homeReferences;

  /// No description provided for @homeReferencesDesc.
  ///
  /// In en, this message translates to:
  /// **'Sources used'**
  String get homeReferencesDesc;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// No description provided for @homeSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Language, look, text'**
  String get homeSettingsDesc;

  /// No description provided for @homeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get homeContinue;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get settingsAbout;

  /// No description provided for @settingsDesignGallery.
  ///
  /// In en, this message translates to:
  /// **'Design system (development)'**
  String get settingsDesignGallery;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @textSizePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get textSizePreview;

  /// No description provided for @textSizeSample.
  ///
  /// In en, this message translates to:
  /// **'This is sample text showing the size you chose.'**
  String get textSizeSample;

  /// No description provided for @textSizePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String textSizePercent(int percent);

  /// No description provided for @textSizeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get textSizeSmaller;

  /// No description provided for @textSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get textSizeLarger;

  /// No description provided for @textSizeSystemNote.
  ///
  /// In en, this message translates to:
  /// **'Your device\'s text size setting is also applied.'**
  String get textSizeSystemNote;

  /// No description provided for @aboutPurpose.
  ///
  /// In en, this message translates to:
  /// **'Barosalaada helps you learn Wudu, Salah and the prayer times according to the Shafi\'i school, without needing the internet.'**
  String get aboutPurpose;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Content review'**
  String get aboutReviewTitle;

  /// No description provided for @aboutReviewBody.
  ///
  /// In en, this message translates to:
  /// **'All religious content will be written and approved by qualified scholars. This development build contains no verified religious content.'**
  String get aboutReviewBody;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'No data leaves your device. The app does not use the internet.'**
  String get aboutPrivacyBody;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get aboutLicenses;

  /// No description provided for @devContentBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample content — development only. Not a religious ruling.'**
  String get devContentBanner;

  /// No description provided for @devItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample item {number}'**
  String devItemTitle(int number);

  /// No description provided for @devItemBody.
  ///
  /// In en, this message translates to:
  /// **'The real text will be written by scholars and then reviewed.'**
  String get devItemBody;

  /// No description provided for @devIntroBody.
  ///
  /// In en, this message translates to:
  /// **'This introduction will be written by scholars. A short explanation will appear here.'**
  String get devIntroBody;

  /// No description provided for @devStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample step {number}'**
  String devStepTitle(int number);

  /// No description provided for @devStepBody.
  ///
  /// In en, this message translates to:
  /// **'The explanation for this step is awaiting the scholars\' text.'**
  String get devStepBody;

  /// No description provided for @devTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation: awaiting review'**
  String get devTranslation;

  /// No description provided for @devReferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample reference {number}'**
  String devReferenceTitle(int number);

  /// No description provided for @devReferenceDetail.
  ///
  /// In en, this message translates to:
  /// **'Book title, author, chapter and page will be entered by reviewers.'**
  String get devReferenceDetail;

  /// No description provided for @devComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample comparison {number}'**
  String devComparisonTitle(int number);

  /// No description provided for @devRakahNote.
  ///
  /// In en, this message translates to:
  /// **'Rak\'ah count shown here is development data and must be reviewed.'**
  String get devRakahNote;

  /// No description provided for @illustrationPending.
  ///
  /// In en, this message translates to:
  /// **'Illustration in preparation'**
  String get illustrationPending;

  /// No description provided for @illustrationPendingNote.
  ///
  /// In en, this message translates to:
  /// **'A scholar-approved illustration will appear here.'**
  String get illustrationPendingNote;

  /// No description provided for @classPillar.
  ///
  /// In en, this message translates to:
  /// **'Pillar'**
  String get classPillar;

  /// No description provided for @classObligatory.
  ///
  /// In en, this message translates to:
  /// **'Obligatory'**
  String get classObligatory;

  /// No description provided for @classCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get classCondition;

  /// No description provided for @classSunnahEmphasised.
  ///
  /// In en, this message translates to:
  /// **'Emphasised Sunnah'**
  String get classSunnahEmphasised;

  /// No description provided for @classSunnahAbad.
  ///
  /// In en, this message translates to:
  /// **'Sunnah (ab\'ad)'**
  String get classSunnahAbad;

  /// No description provided for @classSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah'**
  String get classSunnah;

  /// No description provided for @classRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get classRecommended;

  /// No description provided for @classDisliked.
  ///
  /// In en, this message translates to:
  /// **'Disliked'**
  String get classDisliked;

  /// No description provided for @classWuduNullifier.
  ///
  /// In en, this message translates to:
  /// **'Breaks Wudu'**
  String get classWuduNullifier;

  /// No description provided for @classSalahInvalidator.
  ///
  /// In en, this message translates to:
  /// **'Invalidates prayer'**
  String get classSalahInvalidator;

  /// No description provided for @classInvalidatingMistake.
  ///
  /// In en, this message translates to:
  /// **'Invalidating mistake'**
  String get classInvalidatingMistake;

  /// No description provided for @classCorrectableMistake.
  ///
  /// In en, this message translates to:
  /// **'Correctable mistake'**
  String get classCorrectableMistake;

  /// No description provided for @classScholarlyDifference.
  ///
  /// In en, this message translates to:
  /// **'Scholarly difference'**
  String get classScholarlyDifference;

  /// No description provided for @classPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get classPending;

  /// No description provided for @wuduTitle.
  ///
  /// In en, this message translates to:
  /// **'Wudu'**
  String get wuduTitle;

  /// No description provided for @wuduHubIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn Wudu in small parts.'**
  String get wuduHubIntro;

  /// No description provided for @wuduIntro.
  ///
  /// In en, this message translates to:
  /// **'Introduction to Wudu'**
  String get wuduIntro;

  /// No description provided for @wuduConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions of Wudu'**
  String get wuduConditions;

  /// No description provided for @wuduObligatory.
  ///
  /// In en, this message translates to:
  /// **'Obligatory Acts of Wudu'**
  String get wuduObligatory;

  /// No description provided for @wuduSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah Acts of Wudu'**
  String get wuduSunnah;

  /// No description provided for @wuduGuide.
  ///
  /// In en, this message translates to:
  /// **'How to Perform Wudu'**
  String get wuduGuide;

  /// No description provided for @wuduMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common Wudu Mistakes'**
  String get wuduMistakes;

  /// No description provided for @wuduCompare.
  ///
  /// In en, this message translates to:
  /// **'Correct vs. incorrect'**
  String get wuduCompare;

  /// No description provided for @wuduNullifiers.
  ///
  /// In en, this message translates to:
  /// **'Nullifiers of Wudu'**
  String get wuduNullifiers;

  /// No description provided for @wuduDua.
  ///
  /// In en, this message translates to:
  /// **'Supplication After Wudu'**
  String get wuduDua;

  /// No description provided for @salahTitle.
  ///
  /// In en, this message translates to:
  /// **'Salah'**
  String get salahTitle;

  /// No description provided for @salahHubIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn Salah and the five daily prayers.'**
  String get salahHubIntro;

  /// No description provided for @salahIntro.
  ///
  /// In en, this message translates to:
  /// **'Introduction to Salah'**
  String get salahIntro;

  /// No description provided for @salahConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions of Salah'**
  String get salahConditions;

  /// No description provided for @salahPillars.
  ///
  /// In en, this message translates to:
  /// **'Pillars of Salah'**
  String get salahPillars;

  /// No description provided for @salahSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah acts'**
  String get salahSunnah;

  /// No description provided for @salahPrayers.
  ///
  /// In en, this message translates to:
  /// **'Choose a prayer'**
  String get salahPrayers;

  /// No description provided for @salahPrayersDesc.
  ///
  /// In en, this message translates to:
  /// **'The five daily prayers'**
  String get salahPrayersDesc;

  /// No description provided for @salahRecitations.
  ///
  /// In en, this message translates to:
  /// **'Recitations and supplications'**
  String get salahRecitations;

  /// No description provided for @salahQunut.
  ///
  /// In en, this message translates to:
  /// **'Qunut'**
  String get salahQunut;

  /// No description provided for @salahMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common prayer mistakes'**
  String get salahMistakes;

  /// No description provided for @salahCompare.
  ///
  /// In en, this message translates to:
  /// **'Correct vs. incorrect'**
  String get salahCompare;

  /// No description provided for @salahNullifiers.
  ///
  /// In en, this message translates to:
  /// **'Nullifiers of Salah'**
  String get salahNullifiers;

  /// No description provided for @salahSahw.
  ///
  /// In en, this message translates to:
  /// **'Sujud al-Sahw'**
  String get salahSahw;

  /// No description provided for @salahSahwGuide.
  ///
  /// In en, this message translates to:
  /// **'How to perform it'**
  String get salahSahwGuide;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @rakahCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rak\'ah} other{{count} rak\'ahs}}'**
  String rakahCount(int count);

  /// No description provided for @rakahLabel.
  ///
  /// In en, this message translates to:
  /// **'Rak\'ah {number}'**
  String rakahLabel(int number);

  /// No description provided for @prayerStart.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get prayerStart;

  /// No description provided for @prayerChooseRakah.
  ///
  /// In en, this message translates to:
  /// **'Choose a rak\'ah'**
  String get prayerChooseRakah;

  /// No description provided for @prayerTimeLink.
  ///
  /// In en, this message translates to:
  /// **'Time of this prayer'**
  String get prayerTimeLink;

  /// No description provided for @stepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get completeTitle;

  /// No description provided for @completeBody.
  ///
  /// In en, this message translates to:
  /// **'You have completed this lesson.'**
  String get completeBody;

  /// No description provided for @reviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review again'**
  String get reviewAgain;

  /// No description provided for @backToOverview.
  ///
  /// In en, this message translates to:
  /// **'Back to overview'**
  String get backToOverview;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayer;

  /// No description provided for @translationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translationLabel;

  /// No description provided for @arabicLabel.
  ///
  /// In en, this message translates to:
  /// **'Arabic text'**
  String get arabicLabel;

  /// No description provided for @referencesTitle.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get referencesTitle;

  /// No description provided for @referencesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search references'**
  String get referencesSearch;

  /// No description provided for @referencesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get referencesEmpty;

  /// No description provided for @referenceDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference details'**
  String get referenceDetailTitle;

  /// No description provided for @referenceFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get referenceFieldSource;

  /// No description provided for @referenceFieldAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get referenceFieldAuthor;

  /// No description provided for @referenceFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Chapter and page'**
  String get referenceFieldLocation;

  /// No description provided for @referenceFieldGrade.
  ///
  /// In en, this message translates to:
  /// **'Hadith grading'**
  String get referenceFieldGrade;

  /// No description provided for @referenceFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Review status'**
  String get referenceFieldStatus;

  /// No description provided for @pendingValue.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingValue;

  /// No description provided for @openReference.
  ///
  /// In en, this message translates to:
  /// **'Open reference'**
  String get openReference;

  /// No description provided for @compareCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get compareCorrect;

  /// No description provided for @compareIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get compareIncorrect;

  /// No description provided for @compareExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get compareExplanation;

  /// No description provided for @compareConsequence.
  ///
  /// In en, this message translates to:
  /// **'Religious consequence'**
  String get compareConsequence;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get audioPlay;

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get audioReplay;

  /// No description provided for @audioLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get audioLoading;

  /// No description provided for @audioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No verified recording yet'**
  String get audioUnavailable;

  /// No description provided for @audioError.
  ///
  /// In en, this message translates to:
  /// **'Audio could not be played'**
  String get audioError;

  /// No description provided for @timesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get timesTitle;

  /// No description provided for @timesIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn the natural signs that mark each prayer time.'**
  String get timesIntro;

  /// No description provided for @timesDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This app teaches the signs only. Take the actual times from a trusted local timetable or your mosque.'**
  String get timesDisclaimer;

  /// No description provided for @timeOf.
  ///
  /// In en, this message translates to:
  /// **'{prayer} time'**
  String timeOf(String prayer);

  /// No description provided for @timeStart.
  ///
  /// In en, this message translates to:
  /// **'Start of the time'**
  String get timeStart;

  /// No description provided for @timeEnd.
  ///
  /// In en, this message translates to:
  /// **'End of the time'**
  String get timeEnd;

  /// No description provided for @timeSegments.
  ///
  /// In en, this message translates to:
  /// **'Parts of the time'**
  String get timeSegments;

  /// No description provided for @timeSignsTitle.
  ///
  /// In en, this message translates to:
  /// **'Signs in the sky'**
  String get timeSignsTitle;

  /// No description provided for @phaseNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get phaseNight;

  /// No description provided for @phaseDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get phaseDawn;

  /// No description provided for @phaseSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get phaseSunrise;

  /// No description provided for @phaseMidday.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get phaseMidday;

  /// No description provided for @phaseAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get phaseAfternoon;

  /// No description provided for @phaseLateAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Late afternoon'**
  String get phaseLateAfternoon;

  /// No description provided for @phaseSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get phaseSunset;

  /// No description provided for @phaseTwilight.
  ///
  /// In en, this message translates to:
  /// **'Red twilight'**
  String get phaseTwilight;

  /// No description provided for @phaseDarkNight.
  ///
  /// In en, this message translates to:
  /// **'Full darkness'**
  String get phaseDarkNight;

  /// No description provided for @mistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get mistakesTitle;

  /// No description provided for @mistakesIntro.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes in Wudu and Salah.'**
  String get mistakesIntro;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This page may have moved.'**
  String get notFoundBody;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goHome;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Reviewed content will appear here.'**
  String get emptyBody;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @wuduModeEssential.
  ///
  /// In en, this message translates to:
  /// **'Wudu: Obligatory acts'**
  String get wuduModeEssential;

  /// No description provided for @wuduModeComplete.
  ///
  /// In en, this message translates to:
  /// **'Wudu: Obligatory and Sunnah'**
  String get wuduModeComplete;

  /// No description provided for @wuduModeHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose a learning mode'**
  String get wuduModeHeading;

  /// No description provided for @wuduStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get wuduStart;

  /// No description provided for @wuduContinueAt.
  ///
  /// In en, this message translates to:
  /// **'Continue at step {step}'**
  String wuduContinueAt(int step);

  /// No description provided for @wuduRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get wuduRestart;

  /// No description provided for @wuduRestarted.
  ///
  /// In en, this message translates to:
  /// **'Progress for this mode was cleared. Your preferences are unchanged.'**
  String get wuduRestarted;

  /// No description provided for @wuduStepsHeading.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get wuduStepsHeading;

  /// No description provided for @wuduStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String wuduStepCount(int count);

  /// No description provided for @wuduStepDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get wuduStepDone;

  /// No description provided for @wuduMinimumLabel.
  ///
  /// In en, this message translates to:
  /// **'What is required (minimum)'**
  String get wuduMinimumLabel;

  /// No description provided for @wuduCompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Complete form'**
  String get wuduCompleteLabel;

  /// No description provided for @wuduValidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Boundaries and validity'**
  String get wuduValidityLabel;

  /// No description provided for @wuduMovementLabel.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get wuduMovementLabel;

  /// No description provided for @illustrationChoice.
  ///
  /// In en, this message translates to:
  /// **'Illustration {current} of {total}'**
  String illustrationChoice(int current, int total);

  /// No description provided for @wuduCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'You have completed the Wudu lesson'**
  String get wuduCompleteTitle;

  /// No description provided for @wuduCompleteDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Completing this lesson is for learning only. It does not confirm that your actual wudu is valid.'**
  String get wuduCompleteDisclaimer;

  /// No description provided for @wuduRepeatGuide.
  ///
  /// In en, this message translates to:
  /// **'Repeat the Wudu guide'**
  String get wuduRepeatGuide;

  /// No description provided for @wuduGoToSalah.
  ///
  /// In en, this message translates to:
  /// **'Go to Salah learning'**
  String get wuduGoToSalah;

  /// No description provided for @contentPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'AI-assisted draft, not checked or approved by scholars. Development only. Do not act on it without asking a scholar.'**
  String get contentPreviewBanner;

  /// No description provided for @contentPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Awaiting scholarly approval'**
  String get contentPendingTitle;

  /// No description provided for @contentPendingBody.
  ///
  /// In en, this message translates to:
  /// **'This section opens once scholars have reviewed and approved the content.'**
  String get contentPendingBody;

  /// No description provided for @locatorUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified (a reviewer must check it)'**
  String get locatorUnverified;

  /// No description provided for @locatorVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get locatorVerified;

  /// No description provided for @referenceFieldQuote.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get referenceFieldQuote;

  /// No description provided for @mistakeGroupAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mistakeGroupAll;

  /// No description provided for @mistakeGroupInvalidating.
  ///
  /// In en, this message translates to:
  /// **'Mistakes affecting validity'**
  String get mistakeGroupInvalidating;

  /// No description provided for @mistakeGroupCorrectable.
  ///
  /// In en, this message translates to:
  /// **'Correctable mistakes'**
  String get mistakeGroupCorrectable;

  /// No description provided for @mistakeGroupSunnah.
  ///
  /// In en, this message translates to:
  /// **'Departures from the sunnah'**
  String get mistakeGroupSunnah;

  /// No description provided for @mistakeGroupDisliked.
  ///
  /// In en, this message translates to:
  /// **'Disliked (makruh) practices'**
  String get mistakeGroupDisliked;

  /// No description provided for @mistakeFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter by type'**
  String get mistakeFilterLabel;

  /// No description provided for @mistakeCatIntention.
  ///
  /// In en, this message translates to:
  /// **'Intention'**
  String get mistakeCatIntention;

  /// No description provided for @mistakeCatHands.
  ///
  /// In en, this message translates to:
  /// **'Washing the hands'**
  String get mistakeCatHands;

  /// No description provided for @mistakeCatFace.
  ///
  /// In en, this message translates to:
  /// **'Washing the face'**
  String get mistakeCatFace;

  /// No description provided for @mistakeCatArms.
  ///
  /// In en, this message translates to:
  /// **'Washing the arms'**
  String get mistakeCatArms;

  /// No description provided for @mistakeCatHead.
  ///
  /// In en, this message translates to:
  /// **'Wiping the head'**
  String get mistakeCatHead;

  /// No description provided for @mistakeCatFeet.
  ///
  /// In en, this message translates to:
  /// **'Washing the feet'**
  String get mistakeCatFeet;

  /// No description provided for @mistakeCatSequence.
  ///
  /// In en, this message translates to:
  /// **'Required sequence'**
  String get mistakeCatSequence;

  /// No description provided for @mistakeCatBoundaries.
  ///
  /// In en, this message translates to:
  /// **'Washing boundaries'**
  String get mistakeCatBoundaries;

  /// No description provided for @mistakeCatWaterUsage.
  ///
  /// In en, this message translates to:
  /// **'Water usage'**
  String get mistakeCatWaterUsage;

  /// No description provided for @mistakeCatWaterBlocking.
  ///
  /// In en, this message translates to:
  /// **'Water-blocking substances'**
  String get mistakeCatWaterBlocking;

  /// No description provided for @mistakeCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other common mistakes'**
  String get mistakeCatOther;

  /// No description provided for @comparisonCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get comparisonCorrect;

  /// No description provided for @comparisonIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get comparisonIncorrect;

  /// No description provided for @comparisonCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get comparisonCaution;

  /// No description provided for @mistakeExplanation.
  ///
  /// In en, this message translates to:
  /// **'What the mistake is'**
  String get mistakeExplanation;

  /// No description provided for @mistakeCorrectMethod.
  ///
  /// In en, this message translates to:
  /// **'Correct method'**
  String get mistakeCorrectMethod;

  /// No description provided for @mistakeIncorrectMethod.
  ///
  /// In en, this message translates to:
  /// **'Incorrect method'**
  String get mistakeIncorrectMethod;

  /// No description provided for @mistakeEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect on wudu validity'**
  String get mistakeEffect;

  /// No description provided for @mistakeCorrection.
  ///
  /// In en, this message translates to:
  /// **'Required correction'**
  String get mistakeCorrection;

  /// No description provided for @mistakeRepeat.
  ///
  /// In en, this message translates to:
  /// **'What must be repeated'**
  String get mistakeRepeat;

  /// No description provided for @mistakeIntentionality.
  ///
  /// In en, this message translates to:
  /// **'On purpose, forgetting or not knowing'**
  String get mistakeIntentionality;

  /// No description provided for @mistakeValidYes.
  ///
  /// In en, this message translates to:
  /// **'The wudu remains valid'**
  String get mistakeValidYes;

  /// No description provided for @mistakeValidNo.
  ///
  /// In en, this message translates to:
  /// **'The wudu is not valid'**
  String get mistakeValidNo;

  /// No description provided for @mistakeValidDepends.
  ///
  /// In en, this message translates to:
  /// **'It depends on the situation'**
  String get mistakeValidDepends;

  /// No description provided for @mistakePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous mistake'**
  String get mistakePrevious;

  /// No description provided for @mistakeNext.
  ///
  /// In en, this message translates to:
  /// **'Next mistake'**
  String get mistakeNext;

  /// No description provided for @mistakeCount.
  ///
  /// In en, this message translates to:
  /// **'Mistake {current} of {total}'**
  String mistakeCount(int current, int total);

  /// No description provided for @relatedMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes at this step'**
  String get relatedMistakes;

  /// No description provided for @wuduNonNullifiers.
  ///
  /// In en, this message translates to:
  /// **'Things that do not break wudu'**
  String get wuduNonNullifiers;

  /// No description provided for @wuduDoubts.
  ///
  /// In en, this message translates to:
  /// **'Doubt and certainty'**
  String get wuduDoubts;

  /// No description provided for @wuduPrinciple.
  ///
  /// In en, this message translates to:
  /// **'Legal maxim'**
  String get wuduPrinciple;

  /// No description provided for @nullifierConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get nullifierConditions;

  /// No description provided for @nullifierExceptions.
  ///
  /// In en, this message translates to:
  /// **'Exceptions'**
  String get nullifierExceptions;

  /// No description provided for @nullifierExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get nullifierExamples;

  /// No description provided for @wuduNullifiersMore.
  ///
  /// In en, this message translates to:
  /// **'Related topics'**
  String get wuduNullifiersMore;

  /// No description provided for @classSunnahHayah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah (hay\'at)'**
  String get classSunnahHayah;

  /// No description provided for @salahHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to Pray'**
  String get salahHowTo;

  /// No description provided for @salahHowToDesc.
  ///
  /// In en, this message translates to:
  /// **'The five prayers, rak\'ah by rak\'ah'**
  String get salahHowToDesc;

  /// No description provided for @salahMistakesPending.
  ///
  /// In en, this message translates to:
  /// **'The common mistakes module opens in the next phase. Nothing is shown here yet.'**
  String get salahMistakesPending;

  /// No description provided for @salahRestarted.
  ///
  /// In en, this message translates to:
  /// **'Progress for this prayer was cleared. Your preferences are unchanged.'**
  String get salahRestarted;

  /// No description provided for @salahRakahStep.
  ///
  /// In en, this message translates to:
  /// **'Rak\'ah {rakah} of {total} · Step {step} of {steps}'**
  String salahRakahStep(int rakah, int total, int step, int steps);

  /// No description provided for @salahTumaninah.
  ///
  /// In en, this message translates to:
  /// **'Tuma\'ninah (stillness) is required here'**
  String get salahTumaninah;

  /// No description provided for @salahAloud.
  ///
  /// In en, this message translates to:
  /// **'Recited aloud'**
  String get salahAloud;

  /// No description provided for @salahSilent.
  ///
  /// In en, this message translates to:
  /// **'Recited silently'**
  String get salahSilent;

  /// No description provided for @salahAloudIn.
  ///
  /// In en, this message translates to:
  /// **'Aloud in rak\'ah {list}; silent in the others'**
  String salahAloudIn(String list);

  /// No description provided for @salahAllSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent in every rak\'ah'**
  String get salahAllSilent;

  /// No description provided for @salahAllAloud.
  ///
  /// In en, this message translates to:
  /// **'Aloud in every rak\'ah'**
  String get salahAllAloud;

  /// No description provided for @salahOccurrenceLabel.
  ///
  /// In en, this message translates to:
  /// **'At this point of the prayer'**
  String get salahOccurrenceLabel;

  /// No description provided for @salahFigureHeading.
  ///
  /// In en, this message translates to:
  /// **'Figure in the illustrations'**
  String get salahFigureHeading;

  /// No description provided for @salahMale.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get salahMale;

  /// No description provided for @salahFemale.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get salahFemale;

  /// No description provided for @salahFemaleArtPending.
  ///
  /// In en, this message translates to:
  /// **'Illustrations of a woman have not been prepared yet. No other figure is shown in their place.'**
  String get salahFemaleArtPending;

  /// No description provided for @salahFemaleTextPending.
  ///
  /// In en, this message translates to:
  /// **'Details specific to women in the Shafi\'i school are awaiting scholarly content.'**
  String get salahFemaleTextPending;

  /// No description provided for @salahCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'You have completed the {prayer} lesson'**
  String salahCompleteTitle(String prayer);

  /// No description provided for @salahCompleteDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Completing this lesson is for learning only. It does not mean that an actual prayer was performed, or that a prayer you performed is valid.'**
  String get salahCompleteDisclaimer;

  /// No description provided for @salahRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat this lesson'**
  String get salahRepeat;

  /// No description provided for @salahChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another prayer'**
  String get salahChooseAnother;

  /// No description provided for @salahRakahsHeading.
  ///
  /// In en, this message translates to:
  /// **'Rak\'ahs and steps'**
  String get salahRakahsHeading;

  /// No description provided for @salahRecitationModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get salahRecitationModeLabel;

  /// No description provided for @salahDetailsLink.
  ///
  /// In en, this message translates to:
  /// **'About this prayer'**
  String get salahDetailsLink;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
