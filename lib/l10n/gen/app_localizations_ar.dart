// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Barosalaada';

  @override
  String get appTagline => 'تعلّم الوضوء والصلاة';

  @override
  String get madhhabLine => 'على المذهب الشافعي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navWudu => 'الوضوء';

  @override
  String get navSalah => 'الصلاة';

  @override
  String get navTimes => 'المواقيت';

  @override
  String get languageTitle => 'اختر اللغة';

  @override
  String get languageSubtitle => 'يمكنك تغييرها لاحقًا من الإعدادات.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get homeGreeting => 'السلام عليكم';

  @override
  String get homeSubtitle => 'ماذا تريد أن تتعلم اليوم؟';

  @override
  String get homeLearnWudu => 'تعلّم الوضوء';

  @override
  String get homeLearnWuduDesc => 'خطوة بخطوة';

  @override
  String get homeLearnSalah => 'تعلّم الصلاة';

  @override
  String get homeLearnSalahDesc => 'الصلوات الخمس';

  @override
  String get homePrayerTimes => 'مواقيت الصلاة';

  @override
  String get homePrayerTimesDesc => 'العلامات الطبيعية';

  @override
  String get homeMistakes => 'الأخطاء الشائعة';

  @override
  String get homeMistakesDesc => 'في الوضوء والصلاة';

  @override
  String get homeReferences => 'المراجع';

  @override
  String get homeReferencesDesc => 'المصادر المعتمدة';

  @override
  String get homeSettings => 'الإعدادات';

  @override
  String get homeSettingsDesc => 'اللغة والمظهر والنص';

  @override
  String get homeContinue => 'تابع من حيث توقفت';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTextSize => 'حجم الخط';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String get settingsDesignGallery => 'نظام التصميم (للتطوير)';

  @override
  String get appearanceSystem => 'حسب النظام';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get textSizePreview => 'معاينة';

  @override
  String get textSizeSample => 'هذا نص تجريبي يوضح الحجم الذي اخترته.';

  @override
  String textSizePercent(int percent) {
    return '$percent٪';
  }

  @override
  String get textSizeSmaller => 'تصغير الخط';

  @override
  String get textSizeLarger => 'تكبير الخط';

  @override
  String get textSizeSystemNote => 'يُطبَّق أيضًا حجم الخط المحدد في جهازك.';

  @override
  String get aboutPurpose =>
      'يساعدك هذا التطبيق على تعلّم الوضوء والصلاة ومواقيتها على المذهب الشافعي، دون الحاجة إلى الإنترنت.';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutReviewTitle => 'مراجعة المحتوى';

  @override
  String get aboutReviewBody =>
      'سيكتب المحتوى الشرعي كله علماء مؤهلون ويعتمدونه. لا تحتوي نسخة التطوير هذه على أي محتوى شرعي معتمد.';

  @override
  String get aboutPrivacyTitle => 'الخصوصية';

  @override
  String get aboutPrivacyBody =>
      'لا تغادر أي بيانات جهازك. لا يستخدم التطبيق الإنترنت.';

  @override
  String get aboutLicenses => 'التراخيص';

  @override
  String get devContentBanner =>
      'محتوى تجريبي — للتطوير فقط. ليس حكمًا شرعيًا.';

  @override
  String devItemTitle(int number) {
    return 'عنصر تجريبي $number';
  }

  @override
  String get devItemBody => 'سيكتب العلماء النص الحقيقي ثم يُراجَع.';

  @override
  String get devIntroBody => 'سيكتب العلماء هذه المقدمة. سيظهر هنا شرح موجز.';

  @override
  String devStepTitle(int number) {
    return 'خطوة تجريبية $number';
  }

  @override
  String get devStepBody => 'شرح هذه الخطوة بانتظار نص العلماء.';

  @override
  String get devTranslation => 'الترجمة: بانتظار المراجعة';

  @override
  String devReferenceTitle(int number) {
    return 'مرجع تجريبي $number';
  }

  @override
  String get devReferenceDetail =>
      'سيُدخل المراجعون اسم الكتاب والمؤلف والباب والصفحة.';

  @override
  String devComparisonTitle(int number) {
    return 'مقارنة تجريبية $number';
  }

  @override
  String get devRakahNote =>
      'عدد الركعات المعروض هنا بيانات تطوير ويجب مراجعته.';

  @override
  String get illustrationPending => 'الرسم قيد الإعداد';

  @override
  String get illustrationPendingNote => 'سيظهر هنا رسم معتمد من العلماء.';

  @override
  String get classPillar => 'ركن';

  @override
  String get classObligatory => 'فرض';

  @override
  String get classCondition => 'شرط';

  @override
  String get classSunnahEmphasised => 'سنة مؤكدة';

  @override
  String get classSunnahAbad => 'سنة (أبعاض)';

  @override
  String get classSunnah => 'سنة';

  @override
  String get classRecommended => 'مستحب';

  @override
  String get classDisliked => 'مكروه';

  @override
  String get classWuduNullifier => 'ناقض للوضوء';

  @override
  String get classSalahInvalidator => 'مبطل للصلاة';

  @override
  String get classInvalidatingMistake => 'خطأ مُبطِل';

  @override
  String get classCorrectableMistake => 'خطأ يمكن تداركه';

  @override
  String get classScholarlyDifference => 'خلاف فقهي';

  @override
  String get classPending => 'بانتظار المراجعة';

  @override
  String get wuduTitle => 'الوضوء';

  @override
  String get wuduHubIntro => 'تعلّم الوضوء على أجزاء صغيرة.';

  @override
  String get wuduIntro => 'مقدمة الوضوء';

  @override
  String get wuduConditions => 'شروط الوضوء';

  @override
  String get wuduObligatory => 'فروض الوضوء';

  @override
  String get wuduSunnah => 'سنن الوضوء';

  @override
  String get wuduGuide => 'كيفية الوضوء';

  @override
  String get wuduMistakes => 'أخطاء الوضوء';

  @override
  String get wuduCompare => 'الصحيح والخطأ';

  @override
  String get wuduNullifiers => 'نَوَاقِضُ الْوُضُوءِ';

  @override
  String get wuduDua => 'الدعاء بعد الوضوء';

  @override
  String get salahTitle => 'الصلاة';

  @override
  String get salahHubIntro => 'تعلّم الصلاة والصلوات الخمس.';

  @override
  String get salahIntro => 'مقدمة الصلاة';

  @override
  String get salahConditions => 'شروط الصلاة';

  @override
  String get salahPillars => 'أركان الصلاة';

  @override
  String get salahSunnah => 'سنن الصلاة';

  @override
  String get salahPrayers => 'اختر الصلاة';

  @override
  String get salahPrayersDesc => 'الصلوات الخمس اليومية';

  @override
  String get salahRecitations => 'الأذكار والأدعية';

  @override
  String get salahQunut => 'القنوت';

  @override
  String get salahMistakes => 'أخطاء الصلاة الشائعة';

  @override
  String get salahCompare => 'الصحيح والخطأ';

  @override
  String get salahNullifiers => 'مبطلات الصلاة';

  @override
  String get salahSahw => 'سجود السهو';

  @override
  String get salahSahwGuide => 'كيفية أدائه';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String rakahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ركعة',
      few: '$count ركعات',
      two: 'ركعتان',
      one: 'ركعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String rakahLabel(int number) {
    return 'الركعة $number';
  }

  @override
  String get prayerStart => 'ابدأ التعلم';

  @override
  String get prayerChooseRakah => 'اختر الركعة';

  @override
  String get prayerTimeLink => 'وقت هذه الصلاة';

  @override
  String stepProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get finish => 'إنهاء';

  @override
  String get completeTitle => 'أحسنت!';

  @override
  String get completeBody => 'لقد أكملت هذا الدرس.';

  @override
  String get reviewAgain => 'راجع مرة أخرى';

  @override
  String get backToOverview => 'العودة إلى الصفحة السابقة';

  @override
  String get nextPrayer => 'الصلاة التالية';

  @override
  String get translationLabel => 'الترجمة';

  @override
  String get arabicLabel => 'النص العربي';

  @override
  String get referencesTitle => 'المراجع';

  @override
  String get referencesSearch => 'ابحث في المراجع';

  @override
  String get referencesEmpty => 'لا توجد نتائج';

  @override
  String get referenceDetailTitle => 'تفاصيل المرجع';

  @override
  String get referenceFieldSource => 'المصدر';

  @override
  String get referenceFieldAuthor => 'المؤلف';

  @override
  String get referenceFieldLocation => 'الباب والصفحة';

  @override
  String get referenceFieldGrade => 'درجة الحديث';

  @override
  String get referenceFieldStatus => 'حالة المراجعة';

  @override
  String get pendingValue => 'قيد الانتظار';

  @override
  String get openReference => 'افتح المرجع';

  @override
  String get compareCorrect => 'صحيح';

  @override
  String get compareIncorrect => 'خطأ';

  @override
  String get compareExplanation => 'الشرح';

  @override
  String get compareConsequence => 'الأثر الشرعي';

  @override
  String get audioPlay => 'استمع';

  @override
  String get audioPause => 'إيقاف مؤقت';

  @override
  String get audioReplay => 'إعادة';

  @override
  String get audioLoading => 'جارٍ التحميل…';

  @override
  String get audioUnavailable => 'لا يوجد تسجيل معتمد بعد';

  @override
  String get audioError => 'تعذّر تشغيل الصوت';

  @override
  String get timesTitle => 'مواقيت الصلاة';

  @override
  String get timesIntro => 'تعرّف على العلامات الطبيعية لكل وقت صلاة.';

  @override
  String get timesDisclaimer =>
      'يعلّم هذا التطبيق العلامات فقط. خذ المواقيت الفعلية من تقويم محلي موثوق أو من مسجدك.';

  @override
  String timeOf(String prayer) {
    return 'وقت $prayer';
  }

  @override
  String get timeStart => 'بداية الوقت';

  @override
  String get timeEnd => 'نهاية الوقت';

  @override
  String get timeSegments => 'أقسام الوقت';

  @override
  String get timeSignsTitle => 'علامات السماء';

  @override
  String get phaseNight => 'الليل';

  @override
  String get phaseDawn => 'طلوع الفجر';

  @override
  String get phaseSunrise => 'الشروق';

  @override
  String get phaseMidday => 'منتصف النهار';

  @override
  String get phaseAfternoon => 'بعد الظهر';

  @override
  String get phaseLateAfternoon => 'آخر النهار';

  @override
  String get phaseSunset => 'الغروب';

  @override
  String get phaseTwilight => 'الشفق الأحمر';

  @override
  String get phaseDarkNight => 'الظلام التام';

  @override
  String get mistakesTitle => 'الأخطاء الشائعة';

  @override
  String get mistakesIntro => 'الأخطاء الشائعة في الوضوء والصلاة.';

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String get notFoundBody => 'ربما نُقلت هذه الصفحة.';

  @override
  String get goHome => 'العودة إلى الرئيسية';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get retry => 'حاول مجددًا';

  @override
  String get emptyTitle => 'لا يوجد شيء بعد';

  @override
  String get emptyBody => 'سيظهر المحتوى المعتمد هنا.';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get wuduModeEssential => 'الوضوء: الفروض';

  @override
  String get wuduModeComplete => 'الوضوء: الفروض والسنن';

  @override
  String get wuduModeHeading => 'اختر طريقة التعلم';

  @override
  String get wuduStart => 'ابدأ';

  @override
  String wuduContinueAt(int step) {
    return 'تابع من الخطوة $step';
  }

  @override
  String get wuduRestart => 'ابدأ من جديد';

  @override
  String get wuduRestarted => 'مُسح التقدم في هذه الطريقة، ولم تتغير تفضيلاتك.';

  @override
  String get wuduStepsHeading => 'الخطوات';

  @override
  String wuduStepCount(int count) {
    return '$count خطوات';
  }

  @override
  String get wuduStepDone => 'مكتملة';

  @override
  String get wuduMinimumLabel => 'الواجب (الحد الأدنى)';

  @override
  String get wuduCompleteLabel => 'الصفة الكاملة';

  @override
  String get wuduValidityLabel => 'الحدود والصحة';

  @override
  String get wuduMovementLabel => 'الحركة';

  @override
  String illustrationChoice(int current, int total) {
    return 'الرسم $current من $total';
  }

  @override
  String get wuduCompleteTitle => 'أكملت درس الوضوء';

  @override
  String get wuduCompleteDisclaimer =>
      'إكمال هذا الدرس للتعلم فقط، ولا يثبت صحة وضوئك الفعلي.';

  @override
  String get wuduRepeatGuide => 'أعد دليل الوضوء';

  @override
  String get wuduGoToSalah => 'انتقل إلى تعلم الصلاة';

  @override
  String get contentPreviewBanner =>
      'مسودة بمساعدة الذكاء الاصطناعي، لم يراجعها العلماء ولم يعتمدوها. للتطوير فقط، فلا تعمل بها دون سؤال عالم.';

  @override
  String get contentPendingTitle => 'بانتظار اعتماد العلماء';

  @override
  String get contentPendingBody =>
      'يُفتح هذا القسم بعد مراجعة العلماء للمحتوى واعتماده.';

  @override
  String get locatorUnverified => 'غير موثق (يجب أن يتحقق منه مراجع)';

  @override
  String get locatorVerified => 'موثق';

  @override
  String get referenceFieldQuote => 'النص';

  @override
  String get mistakeGroupAll => 'الكل';

  @override
  String get mistakeGroupInvalidating => 'أخطاء تؤثر في صحة الوضوء';

  @override
  String get mistakeGroupCorrectable => 'أخطاء يمكن تداركها';

  @override
  String get mistakeGroupSunnah => 'مخالفة السنة';

  @override
  String get mistakeGroupDisliked => 'المكروهات';

  @override
  String get mistakeFilterLabel => 'التصفية حسب النوع';

  @override
  String get mistakeCatIntention => 'النية';

  @override
  String get mistakeCatHands => 'غسل الكفين';

  @override
  String get mistakeCatFace => 'غسل الوجه';

  @override
  String get mistakeCatArms => 'غسل اليدين إلى المرفقين';

  @override
  String get mistakeCatHead => 'مسح الرأس';

  @override
  String get mistakeCatFeet => 'غسل الرجلين';

  @override
  String get mistakeCatSequence => 'الترتيب';

  @override
  String get mistakeCatBoundaries => 'حدود الغسل';

  @override
  String get mistakeCatWaterUsage => 'استعمال الماء';

  @override
  String get mistakeCatWaterBlocking => 'الحائل';

  @override
  String get mistakeCatOther => 'أخطاء أخرى';

  @override
  String get comparisonCorrect => 'صحيح';

  @override
  String get comparisonIncorrect => 'خطأ';

  @override
  String get comparisonCaution => 'تنبيه';

  @override
  String get mistakeExplanation => 'بيان الخطأ';

  @override
  String get mistakeCorrectMethod => 'الطريقة الصحيحة';

  @override
  String get mistakeIncorrectMethod => 'الطريقة الخاطئة';

  @override
  String get mistakeEffect => 'الأثر على صحة الوضوء';

  @override
  String get mistakeCorrection => 'التدارك المطلوب';

  @override
  String get mistakeRepeat => 'ما يجب إعادته';

  @override
  String get mistakeIntentionality => 'العمد والسهو والجهل';

  @override
  String get mistakeValidYes => 'الوضوء صحيح';

  @override
  String get mistakeValidNo => 'الوضوء غير صحيح';

  @override
  String get mistakeValidDepends => 'يتوقف على الحال';

  @override
  String get mistakePrevious => 'الخطأ السابق';

  @override
  String get mistakeNext => 'الخطأ التالي';

  @override
  String mistakeCount(int current, int total) {
    return 'الخطأ $current من $total';
  }

  @override
  String get relatedMistakes => 'أخطاء شائعة في هذه الخطوة';

  @override
  String get wuduNonNullifiers => 'ما لا ينقض الوضوء';

  @override
  String get wuduDoubts => 'الشك واليقين';

  @override
  String get wuduPrinciple => 'القاعدة الفقهية';

  @override
  String get nullifierConditions => 'الشروط';

  @override
  String get nullifierExceptions => 'المستثنيات';

  @override
  String get nullifierExamples => 'أمثلة';

  @override
  String get wuduNullifiersMore => 'مواضيع ذات صلة';

  @override
  String get classSunnahHayah => 'سنة (هيئات)';

  @override
  String get salahHowTo => 'كيفية الصلاة';

  @override
  String get salahHowToDesc => 'الصلوات الخمس ركعةً ركعة';

  @override
  String get salahMistakesPending =>
      'تُفتح وحدة الأخطاء الشائعة في المرحلة التالية، ولا يُعرض هنا شيء بعد.';

  @override
  String get salahRestarted => 'مُسح تقدّم هذه الصلاة، ولم تتغير تفضيلاتك.';

  @override
  String salahRakahStep(int rakah, int total, int step, int steps) {
    return 'الركعة $rakah من $total · الخطوة $step من $steps';
  }

  @override
  String get salahTumaninah => 'تجب الطمأنينة هنا';

  @override
  String get salahAloud => 'جهرية';

  @override
  String get salahSilent => 'سرية';

  @override
  String salahAloudIn(String list) {
    return 'جهرٌ في الركعة $list وسرٌّ في غيرها';
  }

  @override
  String get salahAllSilent => 'سرٌّ في كل الركعات';

  @override
  String get salahAllAloud => 'جهرٌ في كل الركعات';

  @override
  String get salahOccurrenceLabel => 'في هذا الموضع من الصلاة';

  @override
  String get salahFigureHeading => 'الشخص في الرسوم';

  @override
  String get salahMale => 'رجل';

  @override
  String get salahFemale => 'امرأة';

  @override
  String get salahFemaleArtPending =>
      'لم تُعدّ رسوم المرأة بعد، ولا يُعرض شخص آخر مكانها.';

  @override
  String get salahFemaleTextPending =>
      'تفاصيل صلاة المرأة الخاصة بها عند الشافعية بانتظار نصّ العلماء.';

  @override
  String salahCompleteTitle(String prayer) {
    return 'أتممت درس $prayer';
  }

  @override
  String get salahCompleteDisclaimer =>
      'إتمام هذا الدرس للتعلّم فقط، ولا يعني أداء صلاة فعلية ولا صحة صلاة أدّيتها.';

  @override
  String get salahRepeat => 'أعد هذا الدرس';

  @override
  String get salahChooseAnother => 'اختر صلاة أخرى';

  @override
  String get salahRakahsHeading => 'الركعات والخطوات';

  @override
  String get salahRecitationModeLabel => 'القراءة';

  @override
  String get salahDetailsLink => 'عن هذه الصلاة';
}
