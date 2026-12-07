/// Paths of the bundled image assets (see ASSET_MANIFEST.json).
///
/// Only the arrow and marker icons are bundled. Religious illustrations are
/// registered in pubspec.yaml only after scholarly approval; until then the
/// UI shows the neutral "illustration in preparation" frame (FR-LRN-15).
abstract final class AppAssets {
  static const String _icons = 'assets/images/icons';

  static const String arrowStraight = '$_icons/arrow_straight.svg';
  static const String arrowCurved = '$_icons/arrow_curved.svg';
  static const String arrowWash = '$_icons/arrow_wash.svg';
  static const String arrowWipe = '$_icons/arrow_wipe.svg';
  static const String arrowRaise = '$_icons/arrow_raise.svg';
  static const String arrowLower = '$_icons/arrow_lower.svg';
  static const String arrowBend = '$_icons/arrow_bend.svg';
  static const String arrowHeadTurn = '$_icons/arrow_head_turn.svg';
  static const String arrowIncorrect = '$_icons/arrow_incorrect.svg';
  static const String markerCorrect = '$_icons/marker_correct.svg';
  static const String markerIncorrect = '$_icons/marker_incorrect.svg';
  static const String markerCaution = '$_icons/marker_caution.svg';
  static const String highlightZone = '$_icons/highlight_zone.svg';

  static const List<String> all = <String>[
    arrowStraight,
    arrowCurved,
    arrowWash,
    arrowWipe,
    arrowRaise,
    arrowLower,
    arrowBend,
    arrowHeadTurn,
    arrowIncorrect,
    markerCorrect,
    markerIncorrect,
    markerCaution,
    highlightZone,
  ];
}
