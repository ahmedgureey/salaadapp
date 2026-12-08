// Generates free, code-drawn TEST draft SVGs for the salah steps.
// DRAFTS ONLY: not scholar-approved, never registered in pubspec. Each pose
// follows the asset's alt text in ASSET_MANIFEST.json; nothing is added to
// it. Male figure only: the female illustrations are a separate, unstarted
// set (see SALAH_ASSET_CHECKLIST.md).
// Usage: dart run art_drafts/svg/salah_steps_svg.dart <output-dir>
//
// Same rules as tool/assets/svg_kit.dart: no <text>, <image>, <marker> or
// stroke-dasharray (dashes are separate segments), so flutter_svg renders it.
import 'dart:io';
import 'dart:math' as math;

import 'wudu_steps_svg.dart';

const kClothShade = '#B9AF9C';
const kTrousersShade = '#857C6E';
const kMat = '#DCCFB8';
const kGround = 330.0;

// ------------------------------------------------------------- helpers --

String fill(List<Pt> p, String color, {double opacity = 1}) =>
    '<path d="M${p.map((q) => '${f(q.$1)},${f(q.$2)}').join(' L')} Z" '
    'fill="$color"${opacity < 1 ? ' fill-opacity="$opacity"' : ''}/>';

String dot(Pt c, double r, String color, {double opacity = 1}) =>
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="${f(r)}" fill="$color"'
    '${opacity < 1 ? ' fill-opacity="$opacity"' : ''}/>';

Pt add(Pt a, Pt b) => (a.$1 + b.$1, a.$2 + b.$2);
Pt scale(Pt a, double k) => (a.$1 * k, a.$2 * k);

/// Prayer mat and floor line.
String mat({double x0 = 40, double x1 = 440}) => [
  '<rect x="${f(x0)}" y="${f(kGround)}" width="${f(x1 - x0)}" height="10" '
      'rx="4" fill="$kMat"/>',
  poly([(24, kGround + 10), (456, kGround + 10)], kInk, 2, opacity: .2),
].join('\n');

/// Highlighted contact point: soft fill plus the green ring.
String contact(Pt c, double r, {bool soft = true}) =>
    [if (soft) dot(c, r, kHighlight, opacity: .5), ring(c, r)].join('\n');

/// Draws [content] (drawn around [from]) centred on [to], scaled by [k].
String place(String content, Pt from, Pt to, double k) => g(
  'translate(${f(to.$1 - from.$1 * k)},${f(to.$2 - from.$2 * k)}) '
  'scale(${f(k)})',
  content,
);

// ------------------------------------------------------ side-view figure --

/// Joints of a right-facing (qibla to the right) side-view figure. N = near
/// (right) side, F = far (left) side; far limbs are drawn shaded.
class Pose {
  const Pose({
    required this.head,
    required this.neck,
    required this.sh,
    required this.hip,
    required this.kneeN,
    required this.ankleN,
    required this.toeN,
    required this.elbowN,
    required this.wristN,
    Pt? kneeF,
    Pt? ankleF,
    Pt? toeF,
    Pt? elbowF,
    Pt? wristF,
    this.farOffset = (-6, -3),
  }) : kneeF = kneeF ?? kneeN,
       ankleF = ankleF ?? ankleN,
       toeF = toeF ?? toeN,
       elbowF = elbowF ?? elbowN,
       wristF = wristF ?? wristN;

  final Pt head, neck, sh, hip;
  final Pt kneeN, ankleN, toeN, elbowN, wristN;
  final Pt kneeF, ankleF, toeF, elbowF, wristF;

  /// Shift of the far limbs, so both sides stay visible.
  final Pt farOffset;
}

/// Faceless head: skin disc, hair on the back and top, a small nose bump on
/// the side the figure faces.
String head(Pt c, Pt neck, {double r = 26}) {
  final u = unit(neck, c);
  final v = (-u.$2, u.$1);
  final a = math.atan2(u.$2, u.$1) * 180 / math.pi;
  final nose = add(c, scale(v, r - 2));
  return [
    dot(c, r, kSkin),
    fill(arc(c, r + 1, a + 25, a - 150, 40), kInk),
    tri(add(nose, scale(v, 8)), v, 10, 6, kSkin),
  ].join('\n');
}

String sideFigure(Pose p, {String extraNear = ''}) {
  Pt far(Pt q) => add(q, p.farOffset);
  return [
    // Far arm and leg.
    poly([far(p.sh), far(p.elbowF)], kClothShade, 20),
    poly([far(p.elbowF), far(p.wristF)], kSkinShade, 15),
    dot(far(p.wristF), 9, kSkinShade),
    poly([far(p.hip), far(p.kneeF), far(p.ankleF)], kTrousersShade, 28),
    poly([far(p.ankleF), far(p.toeF)], kSkinShade, 13),
    // Neck and torso (thobe).
    poly([p.sh, p.neck], kSkinShade, 18),
    poly([p.hip, p.sh], kCloth, 50),
    // Near leg.
    poly([p.hip, p.kneeN, p.ankleN], kTrousers, 28),
    poly([p.ankleN, p.toeN], kSkin, 13),
    head(p.head, p.neck),
    // Near arm.
    poly([p.sh, p.elbowN], kCloth, 21),
    poly([p.elbowN, p.wristN], kSkin, 15),
    dot(p.wristN, 10, kSkin),
    extraNear,
  ].join('\n');
}

// Poses ---------------------------------------------------------------------

const standingPose = Pose(
  head: (240, 64),
  neck: (240, 94),
  sh: (240, 110),
  hip: (240, 200),
  kneeN: (242, 266),
  ankleN: (240, 318),
  toeN: (268, 324),
  elbowN: (242, 156),
  wristN: (246, 204),
);

const qiyamPose = Pose(
  head: (247, 66),
  neck: (242, 95),
  sh: (240, 110),
  hip: (240, 200),
  kneeN: (242, 266),
  ankleN: (240, 318),
  toeN: (268, 324),
  elbowN: (236, 156),
  wristN: (268, 168),
  farOffset: (-4, -2),
);

const rukuPose = Pose(
  head: (362, 200),
  neck: (334, 196),
  sh: (316, 196),
  hip: (216, 200),
  kneeN: (220, 264),
  ankleN: (218, 318),
  toeN: (246, 324),
  elbowN: (278, 230),
  wristN: (234, 252),
);

const risingPose = Pose(
  head: (258, 66),
  neck: (254, 96),
  sh: (252, 112),
  hip: (240, 200),
  kneeN: (242, 266),
  ankleN: (240, 318),
  toeN: (268, 324),
  elbowN: (264, 156),
  wristN: (280, 118),
);

const qunutPose = Pose(
  head: (242, 64),
  neck: (240, 94),
  sh: (240, 110),
  hip: (240, 200),
  kneeN: (242, 266),
  ankleN: (240, 318),
  toeN: (268, 324),
  elbowN: (250, 158),
  wristN: (292, 142),
  farOffset: (-8, -6),
);

const toSujudPose = Pose(
  head: (372, 210),
  neck: (348, 212),
  sh: (330, 218),
  hip: (250, 250),
  kneeN: (272, 318),
  ankleN: (198, 310),
  toeN: (212, 328),
  elbowN: (352, 262),
  wristN: (362, 302),
);

const sujudPose = Pose(
  head: (362, 302),
  neck: (340, 290),
  sh: (322, 280),
  hip: (236, 244),
  kneeN: (254, 320),
  ankleN: (182, 308),
  toeN: (198, 326),
  elbowN: (284, 298),
  wristN: (320, 322),
  farOffset: (-10, -4),
);

const jalsaPose = Pose(
  head: (242, 160),
  neck: (238, 188),
  sh: (236, 202),
  hip: (224, 288),
  kneeN: (306, 316),
  ankleN: (204, 298),
  toeN: (218, 326),
  ankleF: (214, 320),
  toeF: (170, 324),
  elbowN: (250, 256),
  wristN: (284, 300),
);

const risingNextPose = Pose(
  head: (326, 210),
  neck: (302, 222),
  sh: (288, 232),
  hip: (222, 284),
  kneeN: (276, 250),
  ankleN: (266, 318),
  toeN: (294, 324),
  elbowN: (264, 280),
  wristN: (246, 322),
);

// ---------------------------------------------------- front-view figure --

/// Standing figure facing the viewer (the qibla is behind the viewer).
/// [arms] draws the arms; the default hangs them at the sides.
String frontFigure({String? arms, String overlay = ''}) => [
  '<rect x="196" y="246" width="40" height="80" rx="10" fill="$kTrousers"/>',
  '<rect x="244" y="246" width="40" height="80" rx="10" fill="$kTrousers"/>',
  '<ellipse cx="214" cy="328" rx="24" ry="8" fill="$kSkin"/>',
  '<ellipse cx="266" cy="328" rx="24" ry="8" fill="$kSkin"/>',
  '<path d="M196,120 L284,120 Q302,124 304,146 L292,256 L188,256 L176,146 '
      'Q178,124 196,120 Z" fill="$kCloth"/>',
  '<rect x="229" y="100" width="22" height="24" rx="6" fill="$kSkinShade"/>',
  '<ellipse cx="209" cy="74" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="271" cy="74" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="240" cy="72" rx="31" ry="38" fill="$kSkin"/>',
  '<path d="M209,66 Q206,32 240,32 Q274,32 271,66 Q262,48 240,46 '
      'Q218,48 209,66 Z" fill="$kInk"/>',
  arms ?? armsDown(),
  overlay,
].join('\n');

String armsDown({double opacity = 1}) => [
  '<g${opacity < 1 ? ' opacity="$opacity"' : ''}>',
  poly([(188, 134), (176, 236)], kCloth, 24),
  poly([(292, 134), (304, 236)], kCloth, 24),
  dot((175, 248), 12, kSkin),
  dot((305, 248), 12, kSkin),
  '</g>',
].join('\n');

/// Hands raised beside the head: palms to the qibla (towards the viewer),
/// palm bases at shoulder level, thumbs by the earlobes.
String armsRaised() => [
  poly([(190, 136), (166, 194)], kCloth, 24),
  poly([(290, 136), (314, 194)], kCloth, 24),
  g('translate(182,126) scale(0.72)', openHand(forearm: 92)),
  g('translate(298,126) scale(0.72)', openHand(forearm: 92, mirror: true)),
].join('\n');

/// Right hand gripping the left wrist below the chest, seen from the front.
String armsFolded() => [
  poly([(190, 136), (184, 196)], kCloth, 24),
  poly([(290, 136), (296, 196)], kCloth, 24),
  // Left forearm across the body (the person's left = viewer's right).
  poly([(296, 196), (236, 190)], kSkinShade, 18),
  dot((228, 190), 13, kSkinShade),
  // Right forearm and hand over the left wrist.
  poly([(184, 196), (244, 184)], kSkin, 18),
  '<rect x="236" y="172" width="38" height="30" rx="12" ${skinStroke()}/>',
].join('\n');

// --------------------------------------------------------------- scenes --

/// Facing the qibla, upright, arms at the sides. No arrows.
String standingBefore() => doc([mat(x0: 150, x1: 330), frontFigure()]);

/// Intention: standing, facing the qibla, a heart on the chest. No
/// movement.
String niyyah() => doc([
  mat(x0: 150, x1: 330),
  frontFigure(
    overlay: [
      dot((240, 176), 34, kHighlight, opacity: .4),
      g(
        'translate(240,178) scale(1.6)',
        '<path d="M0,10 C-18,-4 -14,-20 0,-11 C14,-20 18,-4 0,10 Z" '
            'fill="$kCorrect" stroke="$kHalo" stroke-width="2.5"/>',
      ),
    ].join('\n'),
  ),
]);

/// Takbirat al-ihram: hands raised, palms to the qibla.
String takbir() =>
    doc([mat(x0: 150, x1: 330), frontFigure(arms: armsRaised())]);

/// Raising the hands from the sides to shoulder level.
String raisingHands() => doc([
  mat(x0: 150, x1: 330),
  frontFigure(arms: '${armsDown(opacity: .3)}\n${armsRaised()}'),
  arrow(line((112, 250), (112, 104)), w: 7),
  arrow(line((368, 250), (368, 104)), w: 7),
]);

/// Qiyam: right hand over the left below the chest, eyes on the place of
/// prostration (dashed gaze line).
String qiyam() => doc([
  mat(),
  sideFigure(qiyamPose, extraNear: dot((270, 167), 12, kSkin)),
  dashed(line((268, 76), (360, 326))),
  contact((362, kGround), 12, soft: false),
]);

/// Hands in qiyam (close-up): right hand holding the left wrist, below the
/// chest and above the navel (dashed guides).
String handPlacement() => doc([
  '<rect x="60" y="0" width="360" height="360" fill="$kCloth"/>',
  dashed(line((72, 96), (408, 96))),
  dashed(line((72, 296), (408, 296))),
  // Left forearm from the person's left (viewer's right), back of the hand
  // towards the viewer.
  '<rect x="250" y="168" width="230" height="56" rx="24" fill="$kSkinShade"/>',
  '<rect x="150" y="160" width="118" height="70" rx="24" '
      'fill="$kSkinShade" stroke="$kSkinLine" stroke-width="2"/>',
  // Right forearm from the left, the hand wrapped over the left wrist.
  '<rect x="0" y="176" width="250" height="56" rx="24" fill="$kSkin"/>',
  '<rect x="226" y="150" width="104" height="92" rx="28" ${skinStroke()}/>',
  for (var i = 0; i < 4; i++)
    '<rect x="${238 + i * 22}" y="226" width="18" height="44" rx="9" '
        '${skinStroke()}/>',
  g(
    'translate(238,166) rotate(-28)',
    '<rect x="-8" y="-34" width="16" height="38" rx="8" ${skinStroke()}/>',
  ),
]);

/// Ruku: back and neck level, palms on the knees. Arrow forward and down.
String ruku() => doc([
  mat(),
  sideFigure(rukuPose),
  arrow(quad((150, 96), (300, 40), (404, 152)), w: 7),
]);

/// Rising from ruku with the hands raised to shoulder level. Arrow up.
String risingFromRuku() => doc([
  mat(),
  sideFigure(
    risingPose,
    extraNear:
        '<rect x="272" y="80" width="16" height="40" rx="8" '
        '${skinStroke()}/>',
  ),
  arrow(line((150, 250), (150, 90)), w: 8),
]);

/// I'tidal: fully upright and still, arms at the sides.
String itidal() => doc([mat(), sideFigure(standingPose)]);

/// Going down into sujud: knees (1), then hands (2), then the face (3).
String movingToSujud() => doc([
  mat(),
  sideFigure(toSujudPose),
  badge((300, 300), 1),
  badge((404, 300), 2),
  badge((420, 166), 3),
  arrow(line((452, 92), (452, 300)), w: 7),
]);

/// Sujud with the seven parts marked.
String sujud({bool soft = false}) => doc([
  mat(),
  sideFigure(sujudPose),
  contact((354, kGround - 2), 13, soft: soft),
  contact((320, kGround - 2), 12, soft: soft),
  contact((254, kGround - 2), 13, soft: soft),
  contact((200, kGround - 2), 12, soft: soft),
  if (soft) ...[
    contact((310, kGround - 6), 10),
    contact((244, kGround - 6), 10),
    contact((188, kGround - 6), 10),
  ],
]);

/// Sitting between the two prostrations (iftirash), hands on the thighs.
String jalsa({bool finger = false}) => doc([
  mat(),
  sideFigure(
    jalsaPose,
    extraNear: finger
        ? [
            poly([(290, 296), (300, 274)], kSkin, 7),
            arrow(line((322, 290), (334, 250)), w: 5),
          ].join('\n')
        : '',
  ),
]);

/// Rising for the next rak'ah, supported by the hands on the ground.
String risingNext() => doc([
  mat(),
  place(sideFigure(jalsaPose), (240, 240), (96, 252), .5),
  arrow(line((156, 248), (196, 248)), w: 5),
  sideFigure(risingNextPose),
  arrow(line((410, 300), (410, 110)), w: 8),
]);

/// Iftirash (close-up from behind): the left foot laid flat and sat upon,
/// the right foot upright, toes towards the qibla.
String iftirash() => doc([
  mat(x0: 30, x1: 450),
  // Left foot lying flat under the seat, sole up.
  '<path d="M120,300 Q120,272 170,272 L300,276 Q330,280 330,300 '
      'Q330,322 300,326 L170,328 Q120,328 120,300 Z" ${skinStroke()}/>',
  // Seat and lower back (trousers and thobe), sitting on the left foot.
  '<path d="M110,280 Q110,200 160,170 L320,170 Q370,200 370,280 Z" '
      'fill="$kTrousers"/>',
  '<path d="M130,0 L350,0 L360,190 Q240,210 120,190 Z" fill="$kCloth"/>',
  // Right foot upright on the viewer's right: heel up, sole towards the
  // viewer, toes bent on the ground.
  '<path d="M372,170 Q404,166 410,196 L414,300 Q412,322 392,324 '
      'L370,324 Q354,320 356,300 L352,196 Q354,172 372,170 Z" '
      '${skinStroke()}/>',
  for (var i = 0; i < 4; i++)
    '<ellipse cx="${362 + i * 13}" cy="324" rx="7" ry="6" ${skinStroke(1.5)}/>',
]);

/// Seated figure seen from the qibla, in tawarruk: seat on the ground, the
/// left foot brought out under the right side, the right foot upright.
String seatedFront({bool finger = false, bool showMove = false}) => [
  mat(x0: 60, x1: 420),
  // Seat on the ground and the two knees.
  '<path d="M150,330 Q150,262 196,256 L284,256 Q330,262 330,330 Z" '
      'fill="$kTrousers"/>',
  '<ellipse cx="178" cy="304" rx="58" ry="30" fill="$kTrousers"/>',
  '<ellipse cx="302" cy="304" rx="58" ry="30" fill="$kTrousers"/>',
  // Right foot upright behind the right knee (viewer's left): toes.
  for (var i = 0; i < 4; i++)
    '<ellipse cx="${134 + i * 12}" cy="328" rx="6" ry="6" ${skinStroke(1.5)}/>',
  // Left foot coming out under the right side (viewer's left).
  '<path d="M60,318 Q62,306 80,306 L132,312 Q140,320 132,330 L80,332 '
      'Q62,332 60,318 Z" ${skinStroke()}/>',
  if (showMove) arrow(line((214, 340), (96, 340)), w: 5),
  // Torso, neck and head.
  '<path d="M196,130 L284,130 Q302,134 304,156 L298,276 L182,276 L176,156 '
      'Q178,134 196,130 Z" fill="$kCloth"/>',
  '<rect x="229" y="110" width="22" height="24" rx="6" fill="$kSkinShade"/>',
  '<ellipse cx="209" cy="84" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="271" cy="84" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="240" cy="82" rx="31" ry="38" fill="$kSkin"/>',
  '<path d="M209,76 Q206,42 240,42 Q274,42 271,76 Q262,58 240,56 '
      'Q218,58 209,76 Z" fill="$kInk"/>',
  // Arms down to the hands on the thighs.
  poly([(188, 144), (180, 262)], kCloth, 24),
  poly([(292, 144), (300, 262)], kCloth, 24),
  // Left hand flat on the left thigh (viewer's right).
  '<rect x="284" y="262" width="34" height="40" rx="12" ${skinStroke()}/>',
  // Right hand (viewer's left): closed, or closed with the index raised.
  '<rect x="164" y="262" width="34" height="32" rx="12" ${skinStroke()}/>',
  if (finger) ...[
    '<rect x="170" y="226" width="11" height="40" rx="5.5" '
        '${skinStroke()}/>',
    arrow(line((146, 262), (146, 218)), w: 5),
  ],
].join('\n');

String tawarruk() => doc([seatedFront(showMove: true)]);

String tashahhudFinal() => doc([seatedFront(finger: true)]);

/// Fajr qunut: in i'tidal, hands raised with the palms facing up.
String qunut() => doc([
  mat(),
  sideFigure(
    qunutPose,
    extraNear: [
      '<ellipse cx="284" cy="128" rx="20" ry="7" ${skinStroke()}/>',
      '<ellipse cx="300" cy="138" rx="20" ry="7" ${skinStroke()}/>',
    ].join('\n'),
  ),
]);

/// Taslim: the head turned until the cheek can be seen. [right] is the
/// person's right, which is the viewer's left.
String taslim({required bool right}) => doc([
  '<path d="M90,360 Q96,262 176,234 L304,234 Q384,262 390,360 Z" '
      'fill="$kCloth"/>',
  g(
    'translate(240,150) scale(${right ? '-0.62' : '0.62'},0.62)',
    profileHead(),
  ),
  right
      ? arrow(arc((240, 150), 118, -50, -150), w: 7)
      : arrow(arc((240, 150), 118, -130, -30), w: 7),
]);

/// Sujud al-sahw: rising from the first prostration to the sitting between
/// the two. Upward arrow (sujud → sitting).
String sahwSitting() => doc([
  mat(),
  '<g opacity="0.35">',
  place(sideFigure(sujudPose), (272, 290), (96, 300), .42),
  '</g>',
  arrow(line((150, 300), (150, 150)), w: 7),
  sideFigure(jalsaPose),
]);

/// Sujud al-sahw: prostration (1), sitting, prostration (2), then taslim.
String sujudSahw() {
  final small = sideFigure(sujudPose);
  return doc([
    mat(x0: 20, x1: 460),
    place(small, (272, 290), (66, 286), .42),
    badge((66, 210), 1),
    arrow(line((114, 270), (140, 270)), w: 4),
    place(sideFigure(jalsaPose), (240, 240), (182, 252), .42),
    arrow(line((222, 270), (248, 270)), w: 4),
    place(small, (272, 290), (296, 286), .42),
    badge((296, 210), 2),
    arrow(line((344, 270), (370, 270)), w: 4),
    g('translate(414,262) scale(0.34)', profileHead()),
    arrow(arc((414, 262), 50, -130, -30), w: 4),
  ]);
}

// -------------------------------------------------------------- details --

/// Index finger (close-up): right hand closed with the index raised, the
/// left hand flat on its thigh behind.
String indexFinger() => doc([
  // Far (left) thigh with the flat hand.
  '<rect x="10" y="120" width="460" height="78" rx="38" '
      'fill="$kTrousersShade"/>',
  '<rect x="190" y="104" width="150" height="40" rx="16" '
      'fill="$kSkinShade" stroke="$kSkinLine" stroke-width="2"/>',
  // Near (right) thigh with the closed hand and raised index.
  '<rect x="10" y="236" width="460" height="96" rx="46" fill="$kTrousers"/>',
  '<rect x="0" y="196" width="220" height="50" rx="22" fill="$kSkin"/>',
  '<rect x="196" y="180" width="112" height="72" rx="26" ${skinStroke()}/>',
  for (var i = 0; i < 3; i++)
    poly([(232.0 + i * 22, 236), (232.0 + i * 22, 250)], kSkinLine, 2),
  g(
    'translate(300,196) rotate(28)',
    '<rect x="-10" y="-96" width="20" height="100" rx="10" '
        '${skinStroke()}/>',
  ),
  arrow(line((388, 196), (408, 108)), w: 6),
]);

/// Open hand with the fingers spread, wrist at (0,0), fingers up (-y).
String spreadHand({double forearm = 70}) {
  final b = StringBuffer()
    ..writeln(
      '<rect x="-20" y="-4" width="40" height="${f(forearm)}" '
      'rx="14" ${skinStroke()}/>',
    )
    ..writeln(
      '<rect x="-26" y="-58" width="52" height="60" rx="16" '
      '${skinStroke()}/>',
    );
  const xs = [-19.0, -6.5, 6.5, 19.0];
  const hs = [30.0, 37.0, 35.0, 28.0];
  const rot = [-16.0, -5.0, 5.0, 16.0];
  for (var i = 0; i < 4; i++) {
    b.writeln(
      g(
        'translate(${f(xs[i])},-50) rotate(${f(rot[i])})',
        '<rect x="-5.5" y="${f(-hs[i])}" width="11" '
            'height="${f(hs[i] + 4)}" rx="5.5" ${skinStroke()}/>',
      ),
    );
  }
  b.writeln(
    g(
      'translate(24,-24) rotate(48)',
      '<rect x="-6" y="-30" width="12" height="32" rx="6" ${skinStroke()}/>',
    ),
  );
  return b.toString();
}

/// Hands in ruku (close-up): palm gripping the knee, fingers spread.
String rukuHands() => doc([
  poly([(170, -20), (236, 206)], kTrousers, 96),
  poly([(236, 206), (222, 400)], kTrousers, 88),
  '<ellipse cx="238" cy="206" rx="54" ry="40" fill="$kTrousersShade" '
      'fill-opacity="0.5"/>',
  g('translate(246,168) rotate(195)', spreadHand(forearm: 170)),
]);

/// Hands in sujud (close-up, from above): palms flat level with the
/// shoulders, fingers together towards the qibla (top of the picture).
String sujudHands() => doc([
  '<rect x="120" y="226" width="240" height="160" rx="60" fill="$kCloth"/>',
  dot((240, 196), 46, kInk),
  dashed(line((40, 240), (440, 240))),
  g('translate(80,262)', openHand(forearm: 110)),
  g('translate(400,262)', openHand(forearm: 110, mirror: true)),
]);

/// Feet in sujud (close-up): toes bent, undersides on the ground, pointing
/// to the qibla (right).
String sujudToes() => doc([
  '<rect x="0" y="300" width="480" height="60" fill="$kMat"/>',
  poly([(196, 170), (500, 250)], kTrousers, 74),
  '<path d="M150,110 Q196,96 214,130 L232,262 Q236,282 252,290 L330,294 '
      'Q350,300 340,312 L230,314 Q190,312 184,280 L150,150 Q144,122 150,110 Z" '
      '${skinStroke()}/>',
  for (var i = 0; i < 4; i++)
    '<ellipse cx="${270 + i * 18}" cy="306" rx="9" ry="7" '
        '${skinStroke(1.5)}/>',
  contact((300, 306), 44),
]);

/// Knees in sujud (close-up): both knees resting on the ground.
String sujudKnees() => doc([
  '<rect x="0" y="300" width="480" height="60" fill="$kMat"/>',
  poly([(318, -20), (284, 262)], kTrousersShade, 80),
  poly([(284, 262), (-20, 268)], kTrousersShade, 70),
  poly([(338, -20), (304, 270)], kTrousers, 84),
  poly([(304, 270), (-20, 282)], kTrousers, 72),
  contact((310, 306), 26),
  contact((282, 294), 20),
]);

/// Forehead and nose (close-up): the bare forehead and the nose on the
/// ground.
String sujudForehead() => doc([
  '<rect x="0" y="300" width="480" height="60" fill="$kMat"/>',
  g('translate(250,211) rotate(114.6)', profileHead()),
  contact((246, 300), 22),
  contact((206, 300), 16),
]);

/// Elbows in sujud (close-up, seen from the qibla): elbows lifted off the
/// ground and held away from the sides.
String sujudElbows() => doc([
  '<rect x="0" y="318" width="480" height="42" fill="$kMat"/>',
  '<rect x="186" y="150" width="108" height="110" rx="30" fill="$kCloth"/>',
  poly([(196, 230), (128, 236)], kCloth, 30),
  poly([(284, 230), (352, 236)], kCloth, 30),
  poly([(128, 236), (150, 312)], kSkin, 24),
  poly([(352, 236), (330, 312)], kSkin, 24),
  '<ellipse cx="146" cy="318" rx="30" ry="9" ${skinStroke()}/>',
  '<ellipse cx="334" cy="318" rx="30" ry="9" ${skinStroke()}/>',
  dot((240, 284), 38, kInk),
  dashed(line((114, 254), (114, 312))),
  dashed(line((366, 254), (366, 312))),
  ring((128, 236), 26),
  ring((352, 236), 26),
]);

/// The seven parts of sujud, each highlighted.
String sujudContact() => sujud(soft: true);

void main(List<String> args) {
  final dir = args.isEmpty ? 'art_drafts/svg' : args.first;
  // File names match the ASSET_MANIFEST.json file stems, so
  // tool/build_app_content.dart can attach each draft to its asset id for
  // the content-preview build.
  final scenes = <String, String Function()>{
    'salah_niyyah': niyyah,
    'salah_standing_before': standingBefore,
    'salah_takbir': takbir,
    'salah_raising_hands': raisingHands,
    'salah_qiyam': qiyam,
    'salah_hand_placement': handPlacement,
    'salah_ruku': ruku,
    'salah_rising_from_ruku': risingFromRuku,
    'salah_itidal': itidal,
    'salah_moving_to_sujud': movingToSujud,
    'salah_sujud': sujud,
    'salah_jalsa': jalsa,
    'salah_rising_next_rakah': risingNext,
    'salah_tashahhud_first': () => jalsa(finger: true),
    'salah_iftirash': iftirash,
    'salah_tawarruk': tawarruk,
    'salah_tashahhud_final': tashahhudFinal,
    'salah_qunut': qunut,
    'salah_taslim_right': () => taslim(right: true),
    'salah_taslim_left': () => taslim(right: false),
    'salah_sujud_sahw': sujudSahw,
    'salah_sahw_tashahhud': () => jalsa(finger: true),
    'salah_sahw_sitting': sahwSitting,
    'salah_index_finger': indexFinger,
    'salah_detail_ruku_hands': rukuHands,
    'salah_detail_sujud_hands': sujudHands,
    'salah_detail_sujud_toes': sujudToes,
    'salah_detail_sujud_knees': sujudKnees,
    'salah_detail_sujud_forehead': sujudForehead,
    'salah_detail_sujud_elbows': sujudElbows,
    'salah_detail_sujud_contact': sujudContact,
  };
  scenes.forEach((name, build) {
    File('$dir/$name.svg').writeAsStringSync(build());
    stdout.writeln('wrote $dir/$name.svg');
  });
}
