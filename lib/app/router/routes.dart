/// Route paths (SCREEN_FLOW.md §2). Keep every path here so that navigation
/// tests can visit all of them.
abstract final class Routes {
  static const String splash = '/splash';
  static const String language = '/language';

  static const String home = '/home';
  static const String mistakes = '/mistakes';

  static const String wudu = '/wudu';
  static const String wuduIntro = '/wudu/intro';
  static const String wuduConditions = '/wudu/conditions';
  static const String wuduObligatory = '/wudu/obligatory';
  static const String wuduSunnah = '/wudu/sunnah';
  static const String wuduMistakes = '/wudu/mistakes';
  static const String wuduCompare = '/wudu/compare';
  static const String wuduNullifiers = '/wudu/nullifiers';
  static const String wuduNonNullifiers = '/wudu/non-nullifiers';
  static const String wuduDoubts = '/wudu/doubts';
  static String wuduMistakeDetail(String id) => '/wudu/mistakes/$id';
  static const String wuduDua = '/wudu/dua';
  static const String wuduLearn = '/wudu/learn';
  static String wuduLearnStep(String mode, [int step = 0]) =>
      '/wudu/learn/$mode/$step';
  static String wuduLearnDone(String mode) => '/wudu/learn/$mode/done';

  /// Phase 2 path, kept so saved "continue" links still open (redirects to
  /// the complete mode).
  static String wuduGuide([int step = 0]) => '/wudu/guide/$step';
  static String wuduCompareDetail(String id) => '/wudu/compare/$id';

  static const String salah = '/salah';
  static const String salahIntro = '/salah/intro';
  static const String salahConditions = '/salah/conditions';
  static const String salahPillars = '/salah/pillars';
  static const String salahSunnah = '/salah/sunnah';
  static const String salahPrayers = '/salah/prayers';
  static const String salahRecitations = '/salah/recitations';
  static const String salahQunut = '/salah/qunut';
  static const String salahMistakes = '/salah/mistakes';
  static const String salahCompare = '/salah/compare';
  static const String salahNullifiers = '/salah/nullifiers';
  static const String salahSahw = '/salah/sahw';
  static String salahSahwGuide([int step = 0]) => '/salah/sahw/guide/$step';
  static String salahCompareDetail(String id) => '/salah/compare/$id';
  static String prayer(String prayerId) => '/salah/prayers/$prayerId';
  static String prayerRakahs(String prayerId) =>
      '/salah/prayers/$prayerId/rakah';
  static String prayerGuide(String prayerId, [int step = 0]) =>
      '/salah/prayers/$prayerId/guide/$step';
  static String prayerDone(String prayerId) => '/salah/prayers/$prayerId/done';

  static const String times = '/times';
  static String timeDetail(String prayerId) => '/times/$prayerId';

  static const String references = '/references';
  static String referenceDetail(String id) => '/references/$id';

  static const String settings = '/settings';
  static const String settingsLanguage = '/settings/language';
  static const String settingsAppearance = '/settings/appearance';
  static const String settingsTextSize = '/settings/text-size';
  static const String settingsAbout = '/settings/about';
  static const String settingsGallery = '/settings/gallery';
}
