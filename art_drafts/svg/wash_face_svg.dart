// Generates a TEST draft SVG for the wudu "wash face" step.
// Usage: dart run wash_face_svg.dart <output.svg>
import 'dart:io';
import 'dart:math' as math;

const kCorrect = '#1B7A4A';
const kHalo = '#FFFFFF';
const kWater = '#2C7FB8';
const kHighlight = '#F5BF6B';
const kPanel = '#F1ECE3';
const kInk = '#3A362F';
const kCaution = '#8A5300';
const kSkin = '#D8B48E';
const kSkinShade = '#C9A27B';
const kCloth = '#CFC6B5';

String f(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

typedef Pt = (double, double);

Pt quad(Pt a, Pt c, Pt b, double t) {
  final u = 1 - t;
  return (
    u * u * a.$1 + 2 * u * t * c.$1 + t * t * b.$1,
    u * u * a.$2 + 2 * u * t * c.$2 + t * t * b.$2,
  );
}

List<Pt> sampleQuad(Pt a, Pt c, Pt b, [int n = 60]) => [
  for (var i = 0; i <= n; i++) quad(a, c, b, i / n),
];

List<Pt> sampleLine(Pt a, Pt b, [int n = 30]) => [
  for (var i = 0; i <= n; i++)
    (a.$1 + (b.$1 - a.$1) * i / n, a.$2 + (b.$2 - a.$2) * i / n),
];

/// Splits a polyline into dashes of [dash] length separated by [gap].
List<List<Pt>> dashes(List<Pt> pts, double dash, double gap) {
  final out = <List<Pt>>[];
  var cur = <Pt>[pts.first];
  var on = true;
  var left = dash;
  for (var i = 1; i < pts.length; i++) {
    var a = pts[i - 1];
    final b = pts[i];
    var seg = math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));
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

String poly(List<Pt> p, String stroke, double w) =>
    '<polyline points="${p.map((q) => '${f(q.$1)},${f(q.$2)}').join(' ')}" '
    'fill="none" stroke="$stroke" stroke-width="${f(w)}" '
    'stroke-linecap="round" stroke-linejoin="round"/>';

String head(Pt tip, Pt dir, double len, double half, String fill) {
  final (dx, dy) = dir;
  final bx = tip.$1 - dx * len, by = tip.$2 - dy * len;
  final nx = -dy, ny = dx;
  return '<polygon points="${f(tip.$1)},${f(tip.$2)} '
      '${f(bx + nx * half)},${f(by + ny * half)} '
      '${f(bx - nx * half)},${f(by - ny * half)}" fill="$fill"/>';
}

/// Straight arrow with white halo, in the app's arrow-icon style.
List<String> arrow(Pt from, Pt to, {bool both = false}) {
  final dx = to.$1 - from.$1, dy = to.$2 - from.$2;
  final l = math.sqrt(dx * dx + dy * dy);
  final u = (dx / l, dy / l);
  const hl = 22.0;
  final s = both ? (from.$1 + u.$1 * hl * .8, from.$2 + u.$2 * hl * .8) : from;
  final e = (to.$1 - u.$1 * hl * .8, to.$2 - u.$2 * hl * .8);
  final back = (-u.$1, -u.$2);
  return [
    poly([s, e], kHalo, 15),
    head(to, u, hl + 4, 15, kHalo),
    if (both) head(from, back, hl + 4, 15, kHalo),
    poly([s, e], kCorrect, 8),
    head(to, u, hl, 11, kCorrect),
    if (both) head(from, back, hl, 11, kCorrect),
  ];
}

String drop(double x, double y, double s) =>
    '<path d="M${f(x)},${f(y - 9 * s)} '
    'Q${f(x + 7 * s)},${f(y)} ${f(x)},${f(y + 5 * s)} '
    'Q${f(x - 7 * s)},${f(y)} ${f(x)},${f(y - 9 * s)} Z" fill="$kWater"/>';

void main(List<String> args) {
  const w = 480.0, h = 360.0;
  final b = StringBuffer()
    ..writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 480 360" '
      'width="480" height="360">',
    )
    // Panel
    ..writeln(
      '<rect x="0" y="0" width="$w" height="$h" rx="24" fill="$kPanel"/>',
    )
    // Shoulders and neck
    ..writeln(
      '<path d="M96,360 Q104,300 176,288 L304,288 Q376,300 384,360 Z" '
      'fill="$kCloth"/>',
    )
    ..writeln(
      '<rect x="212" y="250" width="56" height="48" rx="10" fill="$kSkinShade"/>',
    )
    // Ears
    ..writeln('<ellipse cx="160" cy="182" rx="13" ry="24" fill="$kSkinShade"/>')
    ..writeln('<ellipse cx="320" cy="182" rx="13" ry="24" fill="$kSkinShade"/>')
    // Head (faceless)
    ..writeln('<ellipse cx="240" cy="172" rx="80" ry="102" fill="$kSkin"/>')
    // Hair cap above the hairline
    ..writeln(
      '<path d="M160,150 Q156,70 240,68 Q324,70 320,150 '
      'Q300,112 240,108 Q180,112 160,150 Z" fill="$kInk"/>',
    );

  // Face zone: hairline -> under the chin, ear -> ear.
  const zone =
      'M166,148 Q182,114 240,110 Q298,114 314,148 '
      'L318,196 Q310,262 240,278 Q170,262 162,196 Z';
  b.writeln('<path d="$zone" fill="$kHighlight" fill-opacity="0.35"/>');

  final outline = <Pt>[
    ...sampleQuad((166, 148), (182, 114), (240, 110)),
    ...sampleQuad((240, 110), (298, 114), (314, 148)),
    ...sampleLine((314, 148), (318, 196)),
    ...sampleQuad((318, 196), (310, 262), (240, 278)),
    ...sampleQuad((240, 278), (170, 262), (162, 196)),
    ...sampleLine((162, 196), (166, 148)),
  ];
  for (final d in dashes(outline, 10, 7)) {
    b.writeln(poly(d, kCaution, 4));
  }

  // Arrows: top-to-bottom (hairline -> chin) and ear-to-ear.
  for (final s in arrow((240, 122), (240, 268))) {
    b.writeln(s);
  }
  for (final s in arrow((176, 200), (304, 200), both: true)) {
    b.writeln(s);
  }

  // Water drops falling onto the forehead.
  b
    ..writeln(drop(214, 40, 1.1))
    ..writeln(drop(240, 26, 1.3))
    ..writeln(drop(266, 42, 1.0))
    ..writeln(drop(228, 58, 0.8))
    ..writeln(drop(254, 60, 0.8))
    ..writeln('</svg>');

  File(args.first).writeAsStringSync(b.toString());
  stdout.writeln('wrote ${args.first}');
}
