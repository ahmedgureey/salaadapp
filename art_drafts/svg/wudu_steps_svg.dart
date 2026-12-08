// Generates free, code-drawn TEST draft SVGs for the wudu steps.
// DRAFTS ONLY: not scholar-approved, never registered in pubspec.
// Usage: dart run art_drafts/svg/wudu_steps_svg.dart <output-dir>
//
// Same rules as tool/assets/svg_kit.dart: no <text>, <image>, <marker> or
// stroke-dasharray (dashes are separate segments), so flutter_svg renders it.
import 'dart:io';
import 'dart:math' as math;

const kCorrect = '#1B7A4A';
const kHalo = '#FFFFFF';
const kWater = '#2C7FB8';
const kHighlight = '#F5BF6B';
const kPanel = '#F1ECE3';
const kInk = '#3A362F';
const kCaution = '#8A5300';
const kIncorrect = '#B3261E';
const kSkin = '#D8B48E';
const kSkinShade = '#C9A27B';
const kSkinLine = '#B08C66';
const kCloth = '#CFC6B5';
const kTrousers = '#9C9283';
const kMetal = '#A9A49B';

String f(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

typedef Pt = (double, double);

// ------------------------------------------------------------ geometry --

Pt quadAt(Pt a, Pt c, Pt b, double t) {
  final u = 1 - t;
  return (
    u * u * a.$1 + 2 * u * t * c.$1 + t * t * b.$1,
    u * u * a.$2 + 2 * u * t * c.$2 + t * t * b.$2,
  );
}

List<Pt> quad(Pt a, Pt c, Pt b, [int n = 48]) => [
  for (var i = 0; i <= n; i++) quadAt(a, c, b, i / n),
];

List<Pt> line(Pt a, Pt b, [int n = 24]) => [
  for (var i = 0; i <= n; i++)
    (a.$1 + (b.$1 - a.$1) * i / n, a.$2 + (b.$2 - a.$2) * i / n),
];

/// Arc in SVG angles (degrees, y down), from [a0] to [a1].
List<Pt> arc(Pt c, double r, double a0, double a1, [int n = 64]) => [
  for (var i = 0; i <= n; i++)
    (
      c.$1 + r * math.cos((a0 + (a1 - a0) * i / n) * math.pi / 180),
      c.$2 + r * math.sin((a0 + (a1 - a0) * i / n) * math.pi / 180),
    ),
];

double dist(Pt a, Pt b) =>
    math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));

List<List<Pt>> dashes(List<Pt> pts, double dash, double gap) {
  final out = <List<Pt>>[];
  var cur = <Pt>[pts.first];
  var on = true;
  var left = dash;
  for (var i = 1; i < pts.length; i++) {
    var a = pts[i - 1];
    final b = pts[i];
    var seg = dist(a, b);
    while (seg > left) {
      final t = left / seg;
      final m = (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);
      if (on) {
        cur.add(m);
        out.add(cur);
      }
      cur = [m];
      on = !on;
      seg -= left;
      a = m;
      left = on ? dash : gap;
    }
    left -= seg;
    if (on) cur.add(b);
  }
  if (on && cur.length > 1) out.add(cur);
  return out;
}

// ------------------------------------------------------------- drawing --

String poly(List<Pt> p, String stroke, double w, {double opacity = 1}) =>
    '<polyline points="${p.map((q) => '${f(q.$1)},${f(q.$2)}').join(' ')}" '
    'fill="none" stroke="$stroke" stroke-width="${f(w)}" '
    'stroke-linecap="round" stroke-linejoin="round"'
    '${opacity < 1 ? ' stroke-opacity="$opacity"' : ''}/>';

String tri(Pt tip, Pt u, double len, double half, String fill) {
  final bx = tip.$1 - u.$1 * len, by = tip.$2 - u.$2 * len;
  final nx = -u.$2, ny = u.$1;
  return '<polygon points="${f(tip.$1)},${f(tip.$2)} '
      '${f(bx + nx * half)},${f(by + ny * half)} '
      '${f(bx - nx * half)},${f(by - ny * half)}" fill="$fill"/>';
}

Pt unit(Pt a, Pt b) {
  final d = dist(a, b);
  return ((b.$1 - a.$1) / d, (b.$2 - a.$2) / d);
}

/// Arrow along [pts] (straight or curved) with a white halo.
String arrow(
  List<Pt> pts, {
  double w = 8,
  bool both = false,
  String color = kCorrect,
}) {
  final hl = w * 2.75;
  final half = w * 1.4;
  final tip = pts.last;
  final uEnd = unit(pts[pts.length - 4], tip);
  final start = pts.first;
  final uStart = unit(pts[3], start);
  final body = pts
      .where(
        (p) => dist(p, tip) > hl * .8 && (!both || dist(p, start) > hl * .8),
      )
      .toList();
  final b = StringBuffer()
    ..writeln(poly(body, kHalo, w + 7))
    ..writeln(tri(tip, uEnd, hl + 4, half + 4, kHalo));
  if (both) b.writeln(tri(start, uStart, hl + 4, half + 4, kHalo));
  b
    ..writeln(poly(body, color, w))
    ..writeln(tri(tip, uEnd, hl, half, color));
  if (both) b.writeln(tri(start, uStart, hl, half, color));
  return b.toString();
}

/// Correct (tick) / incorrect (cross) marker, same shapes as the app icons.
String mark(Pt c, {required bool ok, double r = 30}) {
  final k = r / 92;
  Pt p(double x, double y) => (c.$1 + (x - 120) * k, c.$2 + (y - 120) * k);
  final w = 20.2 * k;
  return [
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="${f(r + 6 * k + 2)}" '
        'fill="$kHalo"/>',
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="${f(r)}" '
        'fill="${ok ? kCorrect : kIncorrect}"/>',
    if (ok)
      poly([p(78.6, 120), p(110.8, 155), p(166, 86.9)], kHalo, w)
    else ...[
      poly([p(85, 85), p(155, 155)], kHalo, w),
      poly([p(155, 85), p(85, 155)], kHalo, w),
    ],
  ].join('\n');
}

/// Red dashed circle marking a spot the water did not reach.
String dryRing(Pt c, double r) =>
    dashed(arc(c, r, 0, 360, 72), color: kIncorrect, w: 5);

String dashed(List<Pt> pts, {String color = kCaution, double w = 4}) =>
    [for (final d in dashes(pts, 10, 7)) poly(d, color, w)].join('\n');

String ring(Pt c, double r) =>
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="${f(r)}" fill="none" '
    'stroke="$kHalo" stroke-width="11"/>\n'
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="${f(r)}" fill="none" '
    'stroke="$kCorrect" stroke-width="5"/>';

String drop(double x, double y, [double s = 1]) =>
    '<path d="M${f(x)},${f(y - 9 * s)} '
    'Q${f(x + 7 * s)},${f(y)} ${f(x)},${f(y + 5 * s)} '
    'Q${f(x - 7 * s)},${f(y)} ${f(x)},${f(y - 9 * s)} Z" fill="$kWater"/>';

/// Order badge: [n] dots in a ring (1 = first, 2 = second). No text.
String badge(Pt c, int n, {double opacity = 1}) {
  final b = StringBuffer(
    '<g${opacity < 1 ? ' opacity="$opacity"' : ''}>'
    '<circle cx="${f(c.$1)}" cy="${f(c.$2)}" r="20" fill="$kHalo" '
    'stroke="$kCorrect" stroke-width="4"/>',
  );
  for (var i = 0; i < n; i++) {
    final x = c.$1 + (i - (n - 1) / 2) * 13;
    b.write('<circle cx="${f(x)}" cy="${f(c.$2)}" r="5" fill="$kCorrect"/>');
  }
  b.write('</g>');
  return b.toString();
}

String g(String transform, String inner) =>
    '<g transform="$transform">\n$inner\n</g>';

String skinStroke([double w = 2]) =>
    'fill="$kSkin" stroke="$kSkinLine" stroke-width="$w"';

/// Open hand, palm towards the viewer, wrist at (0,0), fingers up (-y).
String openHand({double forearm = 70, bool mirror = false, String? nailColor}) {
  final b = StringBuffer()
    ..writeln(
      '<rect x="-20" y="-4" width="40" height="${f(forearm)}" '
      'rx="14" ${skinStroke()}/>',
    )
    ..writeln(
      '<rect x="-26" y="-58" width="52" height="60" rx="16" '
      '${skinStroke()}/>',
    );
  const xs = [-25.0, -12.0, 1.0, 14.0];
  const hs = [30.0, 37.0, 35.0, 28.0];
  for (var i = 0; i < 4; i++) {
    b.writeln(
      '<rect x="${f(xs[i])}" y="${f(-50 - hs[i])}" width="11" '
      'height="${f(hs[i] + 4)}" rx="5.5" ${skinStroke()}/>',
    );
    if (nailColor != null) {
      b.writeln(
        '<rect x="${f(xs[i] + 1.5)}" y="${f(-48 - hs[i])}" '
        'width="8" height="11" rx="4" fill="$nailColor"/>',
      );
    }
  }
  b.writeln(
    g(
      'translate(24,-24) rotate(38)',
      '<rect x="-6" y="-30" width="12" height="32" rx="6" ${skinStroke()}/>',
    ),
  );
  return mirror ? g('scale(-1,1)', b.toString()) : b.toString();
}

/// Cupped hand seen from the side, holding water. Bowl centred at (0,0).
String cuppedHand() =>
    '<path d="M-38,-6 Q-34,30 0,32 Q34,30 38,-6 L30,-6 Q26,20 0,22 '
    'Q-26,20 -30,-6 Z" ${skinStroke()}/>\n'
    '<ellipse cx="0" cy="2" rx="28" ry="7" fill="$kWater" '
    'fill-opacity="0.85"/>';

/// Faceless head in right-facing profile, centred near (0,0), ~210 tall.
String profileHead({bool highlightHair = false}) {
  const hair =
      'M-84,-14 Q-90,-110 0,-110 Q64,-110 82,-52 '
      'Q44,-78 4,-74 Q-34,-70 -44,-28 Q-62,0 -84,-14 Z';
  return [
    '<rect x="-42" y="50" width="62" height="90" rx="12" fill="$kSkinShade"/>',
    '<path d="M-80,-20 Q-82,-104 0,-106 Q70,-106 80,-40 L86,-14 L102,8 '
        'L86,16 L84,40 Q82,72 50,84 Q10,92 -30,72 Q-74,48 -80,-20 Z" '
        'fill="$kSkin"/>',
    '<ellipse cx="-14" cy="-4" rx="12" ry="20" fill="$kSkinShade"/>',
    '<path d="$hair" fill="$kInk"/>',
    if (highlightHair)
      '<path d="$hair" fill="$kHighlight" fill-opacity="0.45"/>',
  ].join('\n');
}

String doc(List<String> parts) => [
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 480 360" '
      'width="480" height="360">',
  '<rect x="0" y="0" width="480" height="360" rx="24" fill="$kPanel"/>',
  ...parts,
  '</svg>',
].join('\n');

// --------------------------------------------------------------- scenes --

/// Intention: calm standing figure, small heart on the chest. No text.
String intention() => doc([
  // Water jug beside the figure.
  '<path d="M372,250 Q352,262 356,296 Q362,334 400,334 Q438,334 444,296 '
      'Q448,262 428,250 Z" fill="$kMetal"/>',
  '<rect x="384" y="222" width="32" height="32" rx="6" fill="$kMetal"/>',
  '<path d="M416,232 Q446,226 456,204 L462,208 Q452,238 418,246 Z" '
      'fill="$kMetal"/>',
  '<path d="M370,262 Q336,270 348,306 L356,302 Q348,278 372,274 Z" '
      'fill="$kMetal"/>',
  // Figure.
  '<rect x="196" y="246" width="40" height="92" rx="10" fill="$kTrousers"/>',
  '<rect x="244" y="246" width="40" height="92" rx="10" fill="$kTrousers"/>',
  '<ellipse cx="214" cy="340" rx="24" ry="9" fill="$kInk"/>',
  '<ellipse cx="266" cy="340" rx="24" ry="9" fill="$kInk"/>',
  poly([(188, 134), (176, 236)], kCloth, 24),
  poly([(292, 134), (304, 236)], kCloth, 24),
  '<circle cx="175" cy="248" r="12" fill="$kSkin"/>',
  '<circle cx="305" cy="248" r="12" fill="$kSkin"/>',
  '<path d="M196,120 L284,120 Q302,124 304,146 L292,256 L188,256 L176,146 '
      'Q178,124 196,120 Z" fill="$kCloth"/>',
  '<rect x="229" y="100" width="22" height="24" rx="6" fill="$kSkinShade"/>',
  '<ellipse cx="209" cy="74" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="271" cy="74" rx="7" ry="11" fill="$kSkinShade"/>',
  '<ellipse cx="240" cy="72" rx="31" ry="38" fill="$kSkin"/>',
  '<path d="M209,66 Q206,32 240,32 Q274,32 271,66 Q262,48 240,46 '
      'Q218,48 209,66 Z" fill="$kInk"/>',
  // Heart (intention is in the heart).
  '<circle cx="240" cy="176" r="34" fill="$kHighlight" fill-opacity="0.4"/>',
  g(
    'translate(240,178) scale(1.6)',
    '<path d="M0,10 C-18,-4 -14,-20 0,-11 C14,-20 18,-4 0,10 Z" '
        'fill="$kCorrect" stroke="$kHalo" stroke-width="2.5"/>',
  ),
]);

/// Washing the palms under a tap; wrists are the limit.
String washHands() => doc([
  // Tap.
  '<rect x="120" y="18" width="150" height="22" rx="11" fill="$kMetal"/>',
  '<rect x="226" y="26" width="30" height="44" rx="9" fill="$kMetal"/>',
  '<rect x="150" y="6" width="34" height="14" rx="5" fill="$kMetal"/>',
  '<rect x="233" y="70" width="16" height="62" rx="8" fill="$kWater" '
      'fill-opacity="0.75"/>',
  drop(226, 146), drop(254, 150), drop(240, 160, .8),
  // Hands meeting under the stream.
  g(
    'translate(198,300) rotate(24)',
    [
      openHand(forearm: 80, mirror: true),
      dashed(line((-30, 2), (30, 2))),
    ].join('\n'),
  ),
  g(
    'translate(282,300) rotate(-24)',
    [openHand(forearm: 80), dashed(line((-30, 2), (30, 2)))].join('\n'),
  ),
  // Rubbing: two circular arrows around the hands.
  arrow(arc((240, 228), 88, 205, 335), w: 7),
  arrow(arc((240, 228), 88, 25, 155), w: 7),
]);

/// Rinsing the mouth: right hand brings water; circular swirl at the cheek.
String rinseMouth() => doc([
  poly([(318, 272), (420, 380)], kSkin, 34),
  g('translate(214,180)', profileHead()),
  '<ellipse cx="298" cy="222" rx="18" ry="13" fill="$kHighlight" '
      'fill-opacity="0.55"/>',
  g('translate(318,262) rotate(-12)', cuppedHand()),
  arrow(quad((392, 286), (418, 214), (324, 222)), w: 7),
  arrow(arc((262, 214), 20, 40, 320), w: 5),
]);

/// Nose: A) right hand draws water up; B) left hand blows it out.
String rinseNose() => doc([
  poly([(240, 30), (240, 330)], kInk, 2, opacity: .15),
  // A
  badge((36, 36), 1),
  poly([(196, 230), (260, 330)], kSkin, 26),
  g('translate(104,182) scale(0.72)', profileHead()),
  '<ellipse cx="178" cy="182" rx="12" ry="10" fill="$kHighlight" '
      'fill-opacity="0.55"/>',
  g('translate(188,214) scale(0.62) rotate(-10)', cuppedHand()),
  arrow(line((222, 250), (222, 170)), w: 6),
  // B
  badge((276, 36), 2),
  g('translate(344,182) scale(0.72)', profileHead()),
  '<ellipse cx="418" cy="182" rx="12" ry="10" fill="$kHighlight" '
      'fill-opacity="0.55"/>',
  poly([(444, 210), (500, 300)], kSkin, 26),
  '<ellipse cx="440" cy="204" rx="18" ry="14" ${skinStroke()}/>',
  g(
    'translate(422,172) rotate(-20)',
    '<rect x="-4" y="-6" width="26" height="10" rx="5" ${skinStroke()}/>',
  ),
  g(
    'translate(424,194) rotate(10)',
    '<rect x="-4" y="-5" width="26" height="10" rx="5" ${skinStroke()}/>',
  ),
  drop(410, 222, .7), drop(418, 240, .6),
  arrow(line((462, 160), (462, 250)), w: 6),
]);

/// Right arm, fingers to and including the elbow; right before left.
String washArms({bool left = false}) => doc([
  ...orderBadges(left: left),
  // Upper arm and sleeve.
  poly([(398, 150), (452, 40)], kCloth, 58),
  poly([(342, 232), (396, 150)], kSkin, 46),
  // Forearm and hand (side view, fingers to the left).
  '<path d="M150,216 L330,206 Q356,206 360,232 Q356,258 330,258 L150,248 Z" '
      'fill="$kSkin"/>',
  '<circle cx="342" cy="232" r="26" fill="$kSkin"/>',
  '<rect x="58" y="212" width="98" height="38" rx="18" ${skinStroke()}/>',
  '<rect x="118" y="198" width="34" height="15" rx="7" ${skinStroke()}/>',
  // Wet zone: fingertips to just past the elbow.
  '<path d="M52,204 L330,198 Q368,200 372,232 Q368,266 330,266 L52,258 Z" '
      'fill="$kHighlight" fill-opacity="0.38"/>',
  '<circle cx="348" cy="222" r="30" fill="$kHighlight" fill-opacity="0.38"/>',
  dashed(line((336, 178), (392, 214))),
  // Left hand pouring.
  poly([(132, 96), (30, -10)], kSkin, 32),
  g('translate(150,112) rotate(28)', cuppedHand()),
  drop(170, 150), drop(160, 172, .8), drop(176, 188, .7),
  // Direction and the elbow.
  arrow(line((70, 176), (400, 176)), w: 8),
  ring((342, 232), 36),
]);

/// Wiping the head with wet hands: front to back, then back to front.
String wipeHead() => doc([
  g('translate(230,206)', profileHead(highlightHair: true)),
  // Forearm and flat hand on the front of the head.
  poly([(226, 92), (190, -20)], kSkin, 32),
  g(
    'translate(272,100) rotate(14)',
    '<rect x="-52" y="-13" width="104" height="26" rx="13" '
        '${skinStroke()}/>',
  ),
  drop(326, 120, .55), drop(318, 132, .45),
  // 1: front -> back; 2: back -> front.
  arrow(arc((230, 196), 140, -35, -158), w: 7),
  badge((374, 142), 1),
  arrow(arc((230, 196), 164, -162, -40), w: 7),
  badge((58, 190), 2),
]);

/// Ears (close-up): index finger turns inside, thumb rises behind.
String wipeEars() => doc([
  '<rect x="0" y="0" width="480" height="360" rx="24" fill="$kSkin"/>',
  '<path d="M0,24 Q0,0 24,0 L170,0 Q150,40 120,60 Q60,90 0,96 Z" '
      'fill="$kInk"/>',
  // Thumb behind the rim (drawn first so the ear covers part of it).
  '<rect x="314" y="128" width="26" height="150" rx="13" ${skinStroke()}/>',
  // Ear.
  '<path d="M240,70 Q320,72 324,160 Q326,230 280,280 Q262,306 236,300 '
      'Q214,294 220,270 Q228,250 214,236 Q180,200 182,140 Q188,72 240,70 Z" '
      'fill="$kSkinShade" stroke="$kSkinLine" stroke-width="3"/>',
  '<path d="M244,98 Q296,104 296,168 Q296,214 262,246" fill="none" '
      'stroke="$kSkinLine" stroke-width="7" stroke-linecap="round"/>',
  '<ellipse cx="246" cy="190" rx="27" ry="35" fill="#B98F68"/>',
  '<ellipse cx="240" cy="196" rx="8" ry="10" fill="#7E5C3E"/>',
  // Index finger into the ear.
  g(
    'translate(244,188) rotate(40)',
    '<rect x="-10" y="-150" width="20" height="150" rx="10" '
        '${skinStroke()}/>',
  ),
  // Movements.
  arrow(arc((246, 190), 50, 150, 420), w: 6),
  arrow(line((372, 276), (372, 132)), w: 7),
  // Fresh water.
  drop(70, 300, 2.6),
  poly([(104, 286), (124, 286)], kCorrect, 6),
  poly([(114, 276), (114, 296)], kCorrect, 6),
]);

/// Right foot, toes to beyond the ankle; heel and ankle circled.
/// Right (1) is washed before left (2); the current side is emphasised.
List<String> orderBadges({required bool left}) => [
  badge((36, 324), 1, opacity: left ? .35 : 1),
  badge((86, 324), 2, opacity: left ? 1 : .35),
];

String washFeet({bool left = false}) => doc([
  ...orderBadges(left: left),
  '<rect x="150" y="-10" width="82" height="120" fill="$kTrousers"/>',
  '<rect x="152" y="104" width="78" height="104" fill="$kSkin"/>',
  '<path d="M150,196 Q128,230 134,262 Q140,292 176,294 L380,294 '
      'Q412,292 410,272 Q404,250 370,246 L300,232 Q252,220 232,196 Z" '
      'fill="$kSkin" stroke="$kSkinLine" stroke-width="2"/>',
  poly([(378, 260), (386, 290)], kSkinLine, 2),
  poly([(392, 258), (398, 290)], kSkinLine, 2),
  '<circle cx="200" cy="222" r="11" fill="$kSkinShade"/>',
  // Wet zone: whole foot up to just above the ankle.
  '<path d="M148,170 L234,170 L232,196 Q252,220 300,232 L370,246 '
      'Q404,250 410,272 Q412,292 380,294 L176,294 Q140,292 134,262 '
      'Q128,230 148,170 Z" fill="$kHighlight" fill-opacity="0.38"/>',
  dashed(line((140, 170), (242, 170))),
  // Right hand pouring.
  poly([(350, 126), (450, 30)], kSkin, 32),
  g('translate(330,140) rotate(-24)', cuppedHand()),
  drop(318, 182), drop(330, 202, .8), drop(316, 218, .7),
  // Direction, heel, ankle.
  arrow(quad((404, 238), (300, 196), (206, 158)), w: 8),
  ring((150, 268), 28),
  ring((200, 222), 21),
]);

// ---------------------------------------------------- comparison pairs --
// Each pair differs ONLY in the spot being taught (elbow, heel, head,
// face edges). Wet = highlight; dry = red dashed circle.

List<String> armBody() => [
  poly([(398, 150), (452, 40)], kCloth, 58),
  poly([(342, 232), (396, 150)], kSkin, 46),
  '<path d="M150,216 L330,206 Q356,206 360,232 Q356,258 330,258 L150,248 Z" '
      'fill="$kSkin"/>',
  '<circle cx="342" cy="232" r="26" fill="$kSkin"/>',
  '<rect x="58" y="212" width="98" height="38" rx="18" ${skinStroke()}/>',
  '<rect x="118" y="198" width="34" height="15" rx="7" ${skinStroke()}/>',
];

String elbows({required bool ok}) => doc([
  ...armBody(),
  if (ok) ...[
    '<path d="M52,204 L330,198 Q368,200 372,232 Q368,266 330,266 L52,258 Z" '
        'fill="$kHighlight" fill-opacity="0.38"/>',
    '<circle cx="348" cy="222" r="30" fill="$kHighlight" '
        'fill-opacity="0.38"/>',
    arrow(line((70, 176), (400, 176)), w: 8),
    ring((342, 232), 36),
  ] else ...[
    '<path d="M52,204 L290,200 L290,262 L52,258 Z" '
        'fill="$kHighlight" fill-opacity="0.38"/>',
    arrow(line((70, 176), (284, 176)), w: 8, color: kIncorrect),
    dryRing((342, 232), 38),
  ],
  mark((56, 310), ok: ok),
]);

List<String> footBody() => [
  '<rect x="150" y="-10" width="82" height="120" fill="$kTrousers"/>',
  '<rect x="152" y="104" width="78" height="104" fill="$kSkin"/>',
  '<path d="M150,196 Q128,230 134,262 Q140,292 176,294 L380,294 '
      'Q412,292 410,272 Q404,250 370,246 L300,232 Q252,220 232,196 Z" '
      'fill="$kSkin" stroke="$kSkinLine" stroke-width="2"/>',
  poly([(378, 260), (386, 290)], kSkinLine, 2),
  poly([(392, 258), (398, 290)], kSkinLine, 2),
  '<circle cx="200" cy="222" r="11" fill="$kSkinShade"/>',
];

String heels({required bool ok}) => doc([
  ...footBody(),
  if (ok) ...[
    '<path d="M148,170 L234,170 L232,196 Q252,220 300,232 L370,246 '
        'Q404,250 410,272 Q412,292 380,294 L176,294 Q140,292 134,262 '
        'Q128,230 148,170 Z" fill="$kHighlight" fill-opacity="0.38"/>',
    // Hand passing water round the heel.
    poly([(96, 300), (20, 380)], kSkin, 30),
    g(
      'translate(116,276) rotate(-50)',
      '<rect x="-40" y="-13" width="80" height="26" rx="13" '
          '${skinStroke()}/>',
    ),
    arrow(arc((152, 262), 50, 110, 390), w: 6),
  ] else ...[
    // Water only over the top of the foot; the heel stays dry.
    '<path d="M232,196 Q252,220 300,232 L370,246 Q404,250 410,272 '
        'L300,262 Q240,250 212,226 Z" fill="$kHighlight" '
        'fill-opacity="0.38"/>',
    poly([(350, 126), (450, 30)], kSkin, 32),
    g('translate(330,140) rotate(-24)', cuppedHand()),
    drop(318, 182), drop(330, 202, .8), drop(316, 218, .7),
    dryRing((150, 268), 36),
  ],
  mark((60, 60), ok: ok),
]);

/// Nail polish keeps water off the nails (barrier).
String barrier() {
  const polish = '#A23B72';
  // Finger tips in hand-local coordinates (see openHand).
  const xs = [-25.0, -12.0, 1.0, 14.0];
  const hs = [30.0, 37.0, 35.0, 28.0];
  final bounce = StringBuffer();
  for (var i = 0; i < 4; i++) {
    final x = xs[i] + 5.5, y = -52 - hs[i];
    final side = i < 2 ? -1.0 : 1.0;
    bounce
      ..writeln(drop(x, y - 10, .45))
      ..writeln(
        arrow(
          quad((x, y - 4), (x + side * 4, y - 12), (x + side * 12, y - 14)),
          w: 1.6,
          color: kIncorrect,
        ),
      );
  }
  return doc([
    '<rect x="120" y="0" width="150" height="22" rx="11" fill="$kMetal"/>',
    '<rect x="226" y="10" width="30" height="34" rx="9" fill="$kMetal"/>',
    '<rect x="234" y="44" width="14" height="44" rx="7" fill="$kWater" '
        'fill-opacity="0.75"/>',
    g(
      'translate(240,330) scale(2.4)',
      [openHand(forearm: 60, nailColor: polish), bounce.toString()].join('\n'),
    ),
    mark((60, 60), ok: false),
  ]);
}

/// Cap pushed back, wet fingers on the hair (ok) / on the cap only (not ok).
String headWipe({required bool ok}) {
  const cap =
      '<path d="M-64,0 Q-64,-46 0,-46 Q64,-46 64,0 Z" '
      'fill="#E9E4DA" stroke="$kCloth" stroke-width="3"/>\n'
      '<rect x="-66" y="-8" width="132" height="14" rx="5" fill="#E9E4DA" '
      'stroke="$kCloth" stroke-width="3"/>';
  return doc([
    g(
      'translate(230,206)',
      [
        profileHead(highlightHair: ok),
        ok
            ? g('translate(-40,-78) rotate(-38)', cap)
            : g('translate(-6,-92) rotate(-4) scale(1.25)', cap),
      ].join('\n'),
    ),
    if (ok) ...[
      poly([(226, 92), (190, -20)], kSkin, 32),
      g(
        'translate(272,100) rotate(14)',
        '<rect x="-52" y="-13" width="104" height="26" rx="13" '
            '${skinStroke()}/>',
      ),
      drop(326, 120, .55),
      drop(318, 132, .45),
      arrow(arc((230, 196), 150, -28, -78), w: 7),
    ] else ...[
      poly([(214, 52), (180, -20)], kSkin, 32),
      g(
        'translate(254,58) rotate(6)',
        '<rect x="-52" y="-13" width="104" height="26" rx="13" '
            '${skinStroke()}/>',
      ),
      arrow(arc((230, 196), 172, -48, -98), w: 7, color: kIncorrect),
    ],
    mark((60, 60), ok: ok),
  ]);
}

/// Front face (faceless): whole face wet (ok) / edges left dry (not ok).
String face({required bool ok}) {
  const zone =
      'M166,148 Q182,114 240,110 Q298,114 314,148 '
      'L318,196 Q310,262 240,278 Q170,262 162,196 Z';
  final outline = <Pt>[
    ...quad((166, 148), (182, 114), (240, 110)),
    ...quad((240, 110), (298, 114), (314, 148)),
    ...line((314, 148), (318, 196)),
    ...quad((318, 196), (310, 262), (240, 278)),
    ...quad((240, 278), (170, 262), (162, 196)),
    ...line((162, 196), (166, 148)),
  ];
  return doc([
    '<path d="M96,360 Q104,300 176,288 L304,288 Q376,300 384,360 Z" '
        'fill="$kCloth"/>',
    '<rect x="212" y="250" width="56" height="48" rx="10" '
        'fill="$kSkinShade"/>',
    '<ellipse cx="160" cy="182" rx="13" ry="24" fill="$kSkinShade"/>',
    '<ellipse cx="320" cy="182" rx="13" ry="24" fill="$kSkinShade"/>',
    '<ellipse cx="240" cy="172" rx="80" ry="102" fill="$kSkin"/>',
    '<path d="M160,150 Q156,70 240,68 Q324,70 320,150 '
        'Q300,112 240,108 Q180,112 160,150 Z" fill="$kInk"/>',
    if (ok) ...[
      '<path d="$zone" fill="$kHighlight" fill-opacity="0.45"/>',
      dashed(outline),
    ] else ...[
      '<ellipse cx="240" cy="194" rx="46" ry="52" fill="$kHighlight" '
          'fill-opacity="0.45"/>',
      dryRing((240, 128), 20),
      dryRing((240, 266), 20),
      dryRing((174, 194), 18),
      dryRing((306, 194), 18),
    ],
    mark((64, 64), ok: ok),
  ]);
}

void main(List<String> args) {
  final dir = args.isEmpty ? 'art_drafts/svg' : args.first;
  // File names match the ASSET_MANIFEST.json file stems, so
  // tool/build_app_content.dart can attach each draft to its asset id for
  // the content-preview build.
  final scenes = <String, String Function()>{
    'wudu_intention': intention,
    'wudu_wash_hands': washHands,
    'wudu_rinse_mouth': rinseMouth,
    'wudu_rinse_nose': rinseNose,
    'wudu_wash_right_arm': washArms,
    'wudu_wash_left_arm': () => washArms(left: true),
    'wudu_wipe_head': wipeHead,
    'wudu_wipe_ears': wipeEars,
    'wudu_wash_right_foot': washFeet,
    'wudu_wash_left_foot': () => washFeet(left: true),
    'mistake_wudu_elbow_correct': () => elbows(ok: true),
    'mistake_wudu_elbow_dry': () => elbows(ok: false),
    'mistake_wudu_heel_correct': () => heels(ok: true),
    'mistake_wudu_dry_heel': () => heels(ok: false),
    'mistake_wudu_nails_barrier': barrier,
    'mistake_wudu_head_correct': () => headWipe(ok: true),
    'mistake_wudu_head_cap_only': () => headWipe(ok: false),
    'mistake_wudu_face_correct': () => face(ok: true),
    'mistake_wudu_face_incomplete': () => face(ok: false),
  };
  scenes.forEach((name, build) {
    File('$dir/$name.svg').writeAsStringSync(build());
    stdout.writeln('wrote $dir/$name.svg');
  });
}
