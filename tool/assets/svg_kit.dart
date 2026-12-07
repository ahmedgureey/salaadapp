// Hand-built SVG artwork that needs no human figure: the arrow system,
// correct/incorrect markers, prayer-time sky diagrams and abstract
// explanatory graphics.
//
// Every shape is computed here so the scenes stay consistent (same horizon,
// same stick, same sun path). Only features flutter_svg renders reliably are
// used: paths, circles, ellipses, rects, polygons, linear/radial gradients.
// No <text>, no <image>, no <marker>, no stroke-dasharray (dashes are drawn
// as separate segments).
import 'dart:math' as math;

// ---------------------------------------------------------------- colours --

const String kCorrect = '#1B7A4A'; // AppSemanticColors.success (light)
const String kIncorrect = '#B3261E'; // ColorScheme.error (light)
const String kCaution = '#8A5300'; // AppSemanticColors.warning (light)
const String kSunnah = '#7A5C2E'; // ColorScheme.secondary (light)
const String kHalo = '#FFFFFF';
const String kWater = '#2C7FB8';
const String kHighlight = '#F5BF6B';
const String kPanel = '#F1ECE3'; // illustrationBackground (light)
const String kInk = '#3A362F';
const String kZawal = '#2C5F8A'; // tertiary — the zawal (noon) shadow
const String kGhost = '#0B6B4F'; // primary — the stick laid on the ground

String _f(double v) {
  final String s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

class P {
  const P(this.x, this.y);
  final double x;
  final double y;
  P operator +(P o) => P(x + o.x, y + o.y);
  P operator -(P o) => P(x - o.x, y - o.y);
  P operator *(double k) => P(x * k, y * k);
  double get length => math.sqrt(x * x + y * y);
  @override
  String toString() => '${_f(x)},${_f(y)}';
}

/// Minimal SVG document builder.
class Svg {
  Svg(this.width, this.height);

  final double width;
  final double height;
  final StringBuffer _defs = StringBuffer();
  final StringBuffer _body = StringBuffer();

  void def(String s) => _defs.writeln(s);
  void add(String s) => _body.writeln(s);

  void rect(
    double x,
    double y,
    double w,
    double h,
    String fill, {
    double rx = 0,
    double opacity = 1,
  }) => add(
    '<rect x="${_f(x)}" y="${_f(y)}" width="${_f(w)}" height="${_f(h)}"'
    '${rx > 0 ? ' rx="${_f(rx)}"' : ''} fill="$fill"'
    '${opacity < 1 ? ' fill-opacity="${_f2(opacity)}"' : ''}/>',
  );

  void circle(P c, double r, String fill, {double opacity = 1}) => add(
    '<circle cx="${_f(c.x)}" cy="${_f(c.y)}" r="${_f(r)}" fill="$fill"'
    '${opacity < 1 ? ' fill-opacity="${_f2(opacity)}"' : ''}/>',
  );

  void ring(P c, double r, String stroke, double w, {double opacity = 1}) =>
      add(
        '<circle cx="${_f(c.x)}" cy="${_f(c.y)}" r="${_f(r)}" fill="none" '
        'stroke="$stroke" stroke-width="${_f(w)}"'
        '${opacity < 1 ? ' stroke-opacity="${_f2(opacity)}"' : ''}/>',
      );

  void polygon(List<P> pts, String fill, {double opacity = 1}) => add(
    '<polygon points="${pts.join(' ')}" fill="$fill"'
    '${opacity < 1 ? ' fill-opacity="${_f2(opacity)}"' : ''}/>',
  );

  void polyline(
    List<P> pts,
    String stroke,
    double w, {
    double opacity = 1,
    String cap = 'round',
  }) => add(
    '<polyline points="${pts.join(' ')}" fill="none" stroke="$stroke" '
    'stroke-width="${_f(w)}" stroke-linecap="$cap" stroke-linejoin="round"'
    '${opacity < 1 ? ' stroke-opacity="${_f2(opacity)}"' : ''}/>',
  );

  void path(String d, {String fill = 'none', String? stroke, double w = 0}) =>
      add(
        '<path d="$d" fill="$fill"'
        '${stroke != null ? ' stroke="$stroke" stroke-width="${_f(w)}" '
                  'stroke-linecap="round" stroke-linejoin="round"' : ''}/>',
      );

  /// A dashed line drawn as separate segments along [pts].
  void dashed(
    List<P> pts,
    String stroke,
    double w, {
    double dash = 18,
    double gap = 12,
    double opacity = 1,
  }) {
    final List<P> dense = resample(pts, 2);
    double run = 0;
    bool on = true;
    List<P> seg = <P>[dense.first];
    for (int i = 1; i < dense.length; i++) {
      run += (dense[i] - dense[i - 1]).length;
      if (on) seg.add(dense[i]);
      final double limit = on ? dash : gap;
      if (run >= limit) {
        if (on && seg.length > 1) {
          polyline(_thin(seg), stroke, w, opacity: opacity);
        }
        on = !on;
        run = 0;
        seg = <P>[dense[i]];
      }
    }
    if (on && seg.length > 1) polyline(_thin(seg), stroke, w, opacity: opacity);
  }

  /// A dash is short: its start, middle and end points describe it.
  List<P> _thin(List<P> seg) =>
      seg.length <= 3 ? seg : <P>[seg.first, seg[seg.length ~/ 2], seg.last];

  String build() {
    final StringBuffer b = StringBuffer()
      ..writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'viewBox="0 0 ${_f(width)} ${_f(height)}" '
        'width="${_f(width)}" height="${_f(height)}">',
      );
    if (_defs.isNotEmpty) {
      b
        ..writeln('<defs>')
        ..write(_defs)
        ..writeln('</defs>');
    }
    b
      ..write(_body)
      ..writeln('</svg>');
    return b.toString();
  }
}

String _f2(double v) => v.toStringAsFixed(2);

List<P> resample(List<P> pts, double step) {
  final List<P> out = <P>[pts.first];
  for (int i = 1; i < pts.length; i++) {
    final P a = pts[i - 1];
    final P d = pts[i] - a;
    final int n = math.max(1, (d.length / step).ceil());
    for (int k = 1; k <= n; k++) {
      out.add(a + d * (k / n));
    }
  }
  return out;
}

List<P> arcPoints(
  P c,
  double rx,
  double ry,
  double a0,
  double a1, [
  int n = 48,
]) => <P>[
  for (int i = 0; i <= n; i++)
    P(
      c.x + rx * math.cos(a0 + (a1 - a0) * i / n),
      c.y + ry * math.sin(a0 + (a1 - a0) * i / n),
    ),
];

double _rad(double deg) => deg * math.pi / 180;

// ------------------------------------------------------------ arrow system --

/// Draws an arrow along [pts] with a white halo so it reads on light and
/// dark backgrounds. The head is a filled triangle at the last point.
void arrow(
  Svg s,
  List<P> pts, {
  String color = kCorrect,
  double width = 14,
  double head = 34,
  bool dashedBody = false,
}) {
  final P end = pts.last;
  final P before = pts[pts.length - 2];
  final P dir = end - before;
  final double len = dir.length;
  final P u = P(dir.x / len, dir.y / len);
  final P n = P(-u.y, u.x);
  final P base = end - u * head;
  final List<P> body = <P>[...pts.sublist(0, pts.length - 1), base + u * 2];
  final List<P> tri = <P>[
    end,
    base + n * (head * 0.62),
    base - n * (head * 0.62),
  ];
  final List<P> haloTri = <P>[
    end + u * 7,
    base + n * (head * 0.62 + 8) - u * 4,
    base - n * (head * 0.62 + 8) - u * 4,
  ];
  if (dashedBody) {
    s.dashed(body, kHalo, width + 10, dash: 22, gap: 14);
    s.polygon(haloTri, kHalo);
    s.dashed(body, color, width, dash: 22, gap: 14);
  } else {
    s.polyline(body, kHalo, width + 10);
    s.polygon(haloTri, kHalo);
    s.polyline(body, color, width);
  }
  s.polygon(tri, color);
}

void checkMarker(Svg s, P c, double r) {
  s.circle(c, r + 6, kHalo);
  s.circle(c, r, kCorrect);
  s.polyline(
    <P>[c + P(-r * .45, 0), c + P(-r * .1, r * .38), c + P(r * .5, -r * .36)],
    kHalo,
    r * .22,
  );
}

void crossMarker(Svg s, P c, double r) {
  s.circle(c, r + 6, kHalo);
  s.circle(c, r, kIncorrect);
  s.polyline(
    <P>[c + P(-r * .38, -r * .38), c + P(r * .38, r * .38)],
    kHalo,
    r * .22,
  );
  s.polyline(
    <P>[c + P(r * .38, -r * .38), c + P(-r * .38, r * .38)],
    kHalo,
    r * .22,
  );
}

void cautionMarker(Svg s, P c, double r) {
  s.circle(c, r + 6, kHalo);
  s.circle(c, r, kCaution);
  s.polyline(<P>[c + P(0, -r * .5), c + P(0, r * .12)], kHalo, r * .22);
  s.circle(c + P(0, r * .45), r * .13, kHalo);
}

/// Outline star: the "sunnah / optional" badge (never a cross).
void sunnahMarker(Svg s, P c, double r) {
  s.circle(c, r + 6, kHalo);
  s.circle(c, r, kSunnah);
  final List<P> star = <P>[
    for (int i = 0; i < 10; i++)
      c +
          P(
            math.cos(_rad(-90 + i * 36)) * (i.isEven ? r * .62 : r * .26),
            math.sin(_rad(-90 + i * 36)) * (i.isEven ? r * .62 : r * .26),
          ),
  ];
  s.polygon(star, kHalo);
}

void highlightZone(Svg s, P c, double rx, double ry) {
  s.add(
    '<ellipse cx="${_f(c.x)}" cy="${_f(c.y)}" rx="${_f(rx)}" ry="${_f(ry)}" '
    'fill="$kHighlight" fill-opacity="0.35"/>',
  );
  s.dashed(
    arcPoints(c, rx, ry, 0, 2 * math.pi, 96),
    kCaution,
    5,
    dash: 16,
    gap: 10,
  );
}

/// The icon set: name → SVG. 240×240, transparent.
Map<String, String> buildIcons() {
  Svg icon() => Svg(240, 240);
  final Map<String, String> out = <String, String>{};

  out['arrow_straight'] =
      (icon()..let((Svg s) => arrow(s, const <P>[P(36, 120), P(204, 120)])))
          .build();
  out['arrow_curved'] =
      (icon()..let(
            (Svg s) => arrow(
              s,
              arcPoints(const P(120, 124), 72, 72, _rad(160), _rad(400)),
            ),
          ))
          .build();
  out['arrow_wash'] =
      (icon()..let((Svg s) {
            final List<P> wave = <P>[
              for (int i = 0; i <= 40; i++)
                P(32 + i * 4.3, 110 + 18 * math.sin(i / 40 * 3 * math.pi)),
            ];
            arrow(s, wave, color: kWater);
            for (final P d in const <P>[P(70, 172), P(120, 186), P(170, 172)]) {
              _drop(s, d, 13);
            }
          }))
          .build();
  out['arrow_wipe'] =
      (icon()..let(
            (Svg s) => arrow(
              s,
              arcPoints(const P(120, 170), 88, 96, _rad(200), _rad(340)),
              dashedBody: true,
            ),
          ))
          .build();
  out['arrow_raise'] =
      (icon()..let((Svg s) => arrow(s, const <P>[P(120, 210), P(120, 30)])))
          .build();
  out['arrow_lower'] =
      (icon()..let((Svg s) => arrow(s, const <P>[P(120, 30), P(120, 210)])))
          .build();
  out['arrow_bend'] =
      (icon()..let(
            (Svg s) => arrow(
              s,
              arcPoints(const P(54, 196), 150, 150, _rad(-90), _rad(-8)),
            ),
          ))
          .build();
  out['arrow_head_turn'] =
      (icon()..let(
            (Svg s) => arrow(
              s,
              arcPoints(const P(120, 84), 88, 76, _rad(165), _rad(15)),
            ),
          ))
          .build();
  out['arrow_incorrect'] =
      (icon()..let(
            (Svg s) =>
                arrow(s, const <P>[P(36, 120), P(204, 120)], color: kIncorrect),
          ))
          .build();
  out['marker_correct'] =
      (icon()..let((Svg s) => checkMarker(s, const P(120, 120), 92))).build();
  out['marker_incorrect'] =
      (icon()..let((Svg s) => crossMarker(s, const P(120, 120), 92))).build();
  out['marker_caution'] =
      (icon()..let((Svg s) => cautionMarker(s, const P(120, 120), 92))).build();
  out['highlight_zone'] =
      (icon()..let((Svg s) => highlightZone(s, const P(120, 120), 96, 72)))
          .build();
  return out;
}

/// One sheet with every arrow and marker (reference for illustrators).
String buildArrowSheet() {
  final Svg s = Svg(1440, 1080)..rect(0, 0, 1440, 1080, kPanel, rx: 32);
  final Map<String, String> icons = buildIcons();
  final List<String> names = icons.keys.toList();
  for (int i = 0; i < names.length; i++) {
    final double x = 60 + (i % 5) * 270.0;
    final double y = 70 + (i ~/ 5) * 330.0;
    s.rect(x, y, 240, 240, '#FFFFFF', rx: 24, opacity: .7);
    final String inner = icons[names[i]]!
        .replaceFirst(RegExp(r'<svg[^>]*>'), '')
        .replaceFirst('</svg>', '');
    s.add('<g transform="translate(${_f(x)} ${_f(y)})">$inner</g>');
  }
  return s.build();
}

void _drop(Svg s, P c, double r) {
  s.path(
    'M ${_f(c.x)} ${_f(c.y - r * 1.9)} '
    'C ${_f(c.x + r * .9)} ${_f(c.y - r * .7)} ${_f(c.x + r)} ${_f(c.y)} '
    '${_f(c.x)} ${_f(c.y + r)} '
    'C ${_f(c.x - r)} ${_f(c.y)} ${_f(c.x - r * .9)} ${_f(c.y - r * .7)} '
    '${_f(c.x)} ${_f(c.y - r * 1.9)} Z',
    fill: kWater,
    stroke: kHalo,
    w: 4,
  );
}

extension _Let on Svg {
  void let(void Function(Svg s) f) => f(this);
}

// ------------------------------------------------------- prayer-time scenes --
//
// Schematic side view: EAST is on the LEFT, WEST on the RIGHT. The sun moves
// left → right along one fixed arc. An upright stick stands at the centre;
// its shadow lies on the ground line. The shortest (zawal) shadow is drawn in
// blue and kept in later scenes, so "shadow = height (+ zawal shadow)" can be
// read directly; the stick's height is repeated on the ground as a green
// dashed outline.

const double kW = 1440;
const double kH = 1080;
const double kHorizon = 780;
const P kBase = P(720, kHorizon);
const double kStick = 230;
const double kZawalLen = 46;
const P kArcC = P(720, kHorizon);
const double kArcRx = 640;
const double kArcRy = 600;

class Sky {
  const Sky(this.top, this.mid, this.bottom, this.ground, this.ground2);
  final String top;
  final String mid;
  final String bottom;
  final String ground;
  final String ground2;
}

const Sky skyNight = Sky('#060B1A', '#0B1530', '#111C38', '#1E1D1A', '#26241F');
const Sky skyPreDawn = Sky(
  '#08102A',
  '#13214A',
  '#1C2C55',
  '#24231E',
  '#2B2923',
);
const Sky skyDawn = Sky('#1A2C5C', '#4C6A9C', '#C9D3DD', '#4A4434', '#544D3B');
const Sky skyMorning = Sky(
  '#6FA8DC',
  '#A9CBEA',
  '#F3D7A6',
  '#BBA77E',
  '#C6B38A',
);
const Sky skyDay = Sky('#4F92D3', '#86B7E6', '#CFE3F4', '#CDB98E', '#D7C59D');
const Sky skyAfternoon = Sky(
  '#5D93C8',
  '#9BBEE0',
  '#EAD9B0',
  '#C9B386',
  '#D3BF95',
);
const Sky skyYellow = Sky(
  '#7E9CC0',
  '#D8C79A',
  '#F2D27A',
  '#B39B6C',
  '#BDA677',
);
const Sky skySunset = Sky(
  '#33466F',
  '#B5728A',
  '#F2A65A',
  '#6E5A3E',
  '#7A6546',
);
const Sky skyDusk = Sky('#141D3D', '#3C3462', '#B4553E', '#3A3125', '#42382A');

Svg _sceneBase(Sky sky, {String id = 'sky'}) {
  final Svg s = Svg(kW, kH)
    ..def(
      '<linearGradient id="$id" x1="0" y1="0" x2="0" y2="1">'
      '<stop offset="0" stop-color="${sky.top}"/>'
      '<stop offset="0.55" stop-color="${sky.mid}"/>'
      '<stop offset="1" stop-color="${sky.bottom}"/>'
      '</linearGradient>',
    );
  s.rect(0, 0, kW, kHorizon, 'url(#$id)');
  return s;
}

void _ground(Svg s, Sky sky) {
  s.rect(0, kHorizon, kW, kH - kHorizon, sky.ground);
  s.rect(0, kHorizon + 150, kW, kH - kHorizon - 150, sky.ground2);
  s.polyline(
    const <P>[P(0, kHorizon), P(kW, kHorizon)],
    '#000000',
    2,
    opacity: .25,
  );
}

void _stars(
  Svg s,
  int count, {
  double maxY = 640,
  double opacity = .9,
  int seed = 7,
}) {
  int state = seed;
  double rnd() {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return state / 0x7fffffff;
  }

  for (int i = 0; i < count; i++) {
    final P c = P(rnd() * kW, rnd() * maxY);
    s.circle(
      c,
      1.2 + rnd() * 2.2,
      '#FFFFFF',
      opacity: opacity * (.4 + rnd() * .6),
    );
  }
}

void _glow(Svg s, String id, P c, double r, String color, double opacity) {
  s.def(
    '<radialGradient id="$id" cx="${_f(c.x)}" cy="${_f(c.y)}" r="${_f(r)}" '
    'gradientUnits="userSpaceOnUse">'
    '<stop offset="0" stop-color="$color" stop-opacity="${_f2(opacity)}"/>'
    '<stop offset="1" stop-color="$color" stop-opacity="0"/>'
    '</radialGradient>',
  );
  s.rect(0, 0, kW, kHorizon, 'url(#$id)');
}

void _stick(Svg s) {
  s.rect(kBase.x - 10, kHorizon - kStick, 20, kStick, '#4A3820', rx: 5);
  s.add(
    '<ellipse cx="${_f(kBase.x)}" cy="${_f(kHorizon + 4)}" rx="24" ry="7" '
    'fill="#3A2C18"/>',
  );
}

void _sunPath(Svg s, {double opacity = .45}) => s.dashed(
  arcPoints(kArcC, kArcRx, kArcRy, math.pi, 2 * math.pi, 120),
  '#FFFFFF',
  4,
  dash: 14,
  gap: 16,
  opacity: opacity,
);

void _sun(
  Svg s,
  P c, {
  String color = '#FFF4C2',
  double r = 44,
  String id = 'sun',
}) {
  s.def(
    '<radialGradient id="$id" cx="${_f(c.x)}" cy="${_f(c.y)}" r="${_f(r * 3.2)}" '
    'gradientUnits="userSpaceOnUse">'
    '<stop offset="0" stop-color="$color" stop-opacity="0.85"/>'
    '<stop offset="1" stop-color="$color" stop-opacity="0"/>'
    '</radialGradient>',
  );
  s.circle(c, r * 3.2, 'url(#$id)');
  s.circle(c, r, color);
}

/// Point on the sun arc hit by the ray from the shadow tip through the top of
/// the stick. Keeps sun, stick top and shadow tip on one straight line.
P sunForShadow(double signedLength) {
  final P tip = P(kBase.x + signedLength, kHorizon);
  final P top = P(kBase.x, kHorizon - kStick);
  final P d = top - tip;
  // Solve ((x-cx)/rx)^2 + ((y-cy)/ry)^2 = 1 for x = tip + t·d.
  final double ax = d.x / kArcRx, ay = d.y / kArcRy;
  final double bx = (tip.x - kArcC.x) / kArcRx, by = (tip.y - kArcC.y) / kArcRy;
  final double a = ax * ax + ay * ay;
  final double b = 2 * (ax * bx + ay * by);
  final double c = bx * bx + by * by - 1;
  final double t = (-b + math.sqrt(b * b - 4 * a * c)) / (2 * a);
  return tip + d * t;
}

P sunAtDegrees(double deg) => P(
  kArcC.x - kArcRx * math.cos(_rad(deg)),
  kArcC.y - kArcRy * math.sin(_rad(deg)),
);

void _shadow(Svg s, double from, double to, String color, double opacity) {
  final double a = math.max(0, math.min(kW, kBase.x + from));
  final double b = math.max(0, math.min(kW, kBase.x + to));
  s.rect(
    math.min(a, b),
    kHorizon + 2,
    (a - b).abs(),
    30,
    color,
    rx: 6,
    opacity: opacity,
  );
}

void _ray(Svg s, P sun, double tipOffset) => s.dashed(
  <P>[sun, P(kBase.x + tipOffset, kHorizon)],
  '#FFFFFF',
  3,
  dash: 10,
  gap: 12,
  opacity: .7,
);

void _ghost(Svg s, double from) {
  // The stick's height drawn lying on the ground, just above the shadow.
  final double x0 = kBase.x + from;
  final double x1 = x0 - kStick;
  const double y = kHorizon - 16;
  s.rect(x1 + 4, y - 26, kStick - 8, 26, kGhost, rx: 4, opacity: .18);
  s.dashed(
    <P>[
      P(x0 - 4, y),
      P(x1 + 4, y),
      P(x1 + 4, y - 26),
      P(x0 - 4, y - 26),
      P(x0 - 4, y),
    ],
    kGhost,
    7,
    dash: 18,
    gap: 10,
  );
}

/// Shadow scene for the Dhuhr/Asr phases. [excess] is the shadow beyond the
/// zawal shadow, in stick heights (negative = morning shadow to the west).
String _shadowScene(
  Sky sky,
  double excess, {
  bool ghosts = false,
  String? sunColor,
  bool growArrow = false,
  bool shrinkArrow = false,
}) {
  final Svg s = _sceneBase(sky);
  final double len = excess < 0
      ? kZawalLen - excess * kStick
      : -(kZawalLen + excess * kStick);
  final P sun = sunForShadow(len);
  _sunPath(s);
  _sun(s, sun, color: sunColor ?? '#FFF4C2');
  _ground(s, sky);
  if (excess < 0) {
    _shadow(s, 0, len, '#2E2820', .55);
  } else {
    _shadow(s, 0, -kZawalLen, kZawal, 1);
    if (excess > 0) _shadow(s, -kZawalLen, len, '#2E2820', .55);
  }
  if (ghosts) {
    for (int k = 0; k < excess.floor(); k++) {
      _ghost(s, -kZawalLen - k * kStick);
    }
  }
  _ray(s, sun, len);
  _stick(s);
  if (growArrow) {
    arrow(
      s,
      <P>[
        P(kBase.x + len + 30, kHorizon + 60),
        P(kBase.x + len - 120, kHorizon + 60),
      ],
      width: 10,
      head: 26,
    );
  }
  if (shrinkArrow) {
    arrow(
      s,
      <P>[
        P(kBase.x + len + 10, kHorizon + 60),
        P(kBase.x + len - 140, kHorizon + 60),
      ],
      width: 10,
      head: 26,
    );
  }
  return s.build();
}

/// name → SVG for the prayer-time scenes.
Map<String, String> buildPrayerTimeScenes() {
  final Map<String, String> out = <String, String>{};

  // Fajr ---------------------------------------------------------------
  out['prayer_time_false_dawn'] = (() {
    final Svg s = _sceneBase(skyPreDawn);
    _stars(s, 140);
    // Soft vertical streak (stacked translucent layers = soft edges).
    for (int i = 0; i < 6; i++) {
      final double w = 14.0 + i * 12;
      s.polygon(
        <P>[
          P(270 - w, kHorizon - 30),
          P(270 + w, kHorizon - 30),
          P(270 + w * .45, 140 + i * 30),
          P(270 - w * .45, 140 + i * 30),
        ],
        '#E8EEF7',
        opacity: .09,
      );
    }
    _ground(s, skyNight);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_true_dawn'] = (() {
    final Svg s = _sceneBase(skyPreDawn);
    _stars(s, 90, maxY: 520, opacity: .6);
    // Horizontal band of white light along the eastern horizon.
    for (int i = 0; i < 7; i++) {
      s.add(
        '<ellipse cx="260" cy="${_f(kHorizon)}" rx="${_f(260.0 + i * 110)}" ry="${_f(26.0 + i * 16)}" fill="#F4F6FA" fill-opacity="0.12"/>',
      );
    }
    _glow(s, 'tdg', const P(160, kHorizon), 520, '#DCE6F2', .45);
    _ground(s, skyPreDawn);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_isfar'] = (() {
    final Svg s = _sceneBase(skyDawn);
    _glow(s, 'isg', const P(120, kHorizon), 760, '#FCE9C8', .7);
    _ground(s, skyDawn);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_sunrise'] = (() {
    final Svg s = _sceneBase(skyMorning);
    _glow(s, 'srg', const P(220, kHorizon), 700, '#FFC27A', .6);
    _sun(s, const P(220, kHorizon), color: '#F59A2E', r: 52);
    _ground(s, skyMorning);
    return s.build();
  })();

  // Dhuhr --------------------------------------------------------------
  out['prayer_time_dhuhr_before_zawal'] = _shadowScene(
    skyDay,
    -0.55,
    shrinkArrow: true,
  );
  out['prayer_time_zawal'] = _shadowScene(skyDay, 0);
  out['prayer_time_dhuhr_shadow_growing'] = _shadowScene(
    skyDay,
    0.5,
    growArrow: true,
  );

  // Asr ----------------------------------------------------------------
  out['prayer_time_shadow_equal'] = _shadowScene(skyAfternoon, 1, ghosts: true);
  out['prayer_time_shadow_double'] = _shadowScene(
    skyAfternoon,
    2,
    ghosts: true,
  );
  out['prayer_time_yellowing'] = (() {
    final Svg s = _sceneBase(skyYellow);
    final P sun = sunAtDegrees(170);
    _sunPath(s, opacity: .3);
    _sun(s, sun, color: '#EFC24A', r: 42);
    s.ring(sun, 42, '#C9842A', 4);
    _ground(s, skyYellow);
    // A low sun casts a shadow many times the stick height: it runs east
    // (left) off the edge of the picture.
    _shadow(s, 0, -kBase.x, '#2E2820', .45);
    _stick(s);
    return s.build();
  })();

  // Maghrib ------------------------------------------------------------
  out['prayer_time_sunset_touching'] = (() {
    final Svg s = _sceneBase(skySunset);
    _glow(s, 'stg', const P(1290, kHorizon), 640, '#F7B267', .7);
    _sun(s, const P(1290, kHorizon - 44), color: '#EE7B30', r: 44);
    _ground(s, skySunset);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_sunset'] = (() {
    final Svg s = _sceneBase(skySunset);
    _glow(s, 'ssg', const P(1290, kHorizon), 620, '#F28C3A', .75);
    _ground(s, skySunset);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_red_twilight'] = (() {
    final Svg s = _sceneBase(skyDusk);
    _stars(s, 40, maxY: 420, opacity: .6);
    // Red glow along the western horizon, fading upward and sideways.
    for (int i = 0; i < 7; i++) {
      s.add(
        '<ellipse cx="1240" cy="${_f(kHorizon)}" rx="${_f(200.0 + i * 95)}" ry="${_f(30.0 + i * 20)}" fill="#C2412D" fill-opacity="0.13"/>',
      );
    }
    _ground(s, skyDusk);
    _stick(s);
    return s.build();
  })();

  // Isha ---------------------------------------------------------------
  out['prayer_time_twilight_gone'] = (() {
    final Svg s = _sceneBase(skyNight);
    _glow(s, 'tgg', const P(1240, kHorizon), 520, '#2A3F7A', .55);
    _stars(s, 160);
    _ground(s, skyNight);
    _stick(s);
    return s.build();
  })();

  out['prayer_time_night'] = (() {
    final Svg s = _sceneBase(skyNight);
    _stars(s, 260, maxY: 740, seed: 19);
    _ground(s, skyNight);
    _stick(s);
    return s.build();
  })();

  // Overview: the day arc --------------------------------------------------
  out['prayer_time_day_arc'] = (() {
    final Svg s = Svg(kW, kH)
      ..def(
        '<linearGradient id="arc" x1="0" y1="0" x2="1" y2="0">'
        '<stop offset="0" stop-color="#0B1530"/>'
        '<stop offset="0.07" stop-color="#4C6A9C"/>'
        '<stop offset="0.16" stop-color="#F3D7A6"/>'
        '<stop offset="0.30" stop-color="#86B7E6"/>'
        '<stop offset="0.70" stop-color="#86B7E6"/>'
        '<stop offset="0.84" stop-color="#F2D27A"/>'
        '<stop offset="0.90" stop-color="#F2A65A"/>'
        '<stop offset="0.95" stop-color="#3C3462"/>'
        '<stop offset="1" stop-color="#0B1530"/>'
        '</linearGradient>',
      );
    s.rect(0, 0, kW, kHorizon, 'url(#arc)');
    _stars(s, 30, maxY: 600, opacity: .7, seed: 3);
    _ground(s, skyDay);
    // Sun path over the daytime part (sunrise 0.14 → sunset 0.88).
    const double x0 = 0.14 * kW, x1 = 0.88 * kW;
    final List<P> path = <P>[
      for (int i = 0; i <= 80; i++)
        P(x0 + (x1 - x0) * i / 80, kHorizon - 560 * math.sin(math.pi * i / 80)),
    ];
    s.dashed(path, '#FFFFFF', 4, dash: 14, gap: 14, opacity: .7);
    // Phase markers on the timeline (positions from prayer_times.json).
    const List<double> marks = <double>[
      0.02,
      0.05,
      0.10,
      0.14,
      0.50,
      0.66,
      0.76,
      0.83,
      0.88,
      0.92,
      0.95,
      0.98,
    ];
    s.rect(40, 960, kW - 80, 10, '#000000', rx: 5, opacity: .25);
    for (final double m in marks) {
      s.circle(P(m * kW, 965), 14, kHalo);
      s.circle(P(m * kW, 965), 9, kGhost);
    }
    for (final double m in <double>[0.5, 0.66, 0.76, 0.83]) {
      final double t = (m * kW - x0) / (x1 - x0);
      s.circle(
        P(m * kW, kHorizon - 560 * math.sin(math.pi * t)),
        26,
        '#FFF4C2',
      );
    }
    return s.build();
  })();
  return out;
}

// --------------------------------------------------- explanatory graphics --

Svg _panel() => Svg(kW, kH)..rect(0, 0, kW, kH, kPanel, rx: 32);

void _node(Svg s, P c, List<P> glyph) {
  s.circle(c, 86, '#FFFFFF');
  s.ring(c, 86, '#C9C2B4', 4);
  s.polyline(glyph.map((P p) => c + p).toList(), kInk, 16);
}

const List<P> _glyphUpright = <P>[P(0, -50), P(0, 50)];
const List<P> _glyphBow = <P>[P(-40, -24), P(30, -24), P(30, 46)];

void _stillness(Svg s, P c) {
  s.rect(c.x - 70, c.y - 34, 140, 68, kCorrect, rx: 34, opacity: .14);
  for (final double dy in <double>[-14, 0, 14]) {
    s.polyline(<P>[P(c.x - 40, c.y + dy), P(c.x + 40, c.y + dy)], kCorrect, 7);
  }
}

/// Correct row: each position is held (stillness bars) before moving on.
/// Incorrect row: positions run into each other without a pause.
String _tumaninah() {
  final Svg s = _panel();
  const double y1 = 300, y2 = 780;
  final List<List<P>> glyphs = <List<P>>[
    _glyphUpright,
    _glyphBow,
    _glyphUpright,
  ];
  for (int i = 0; i < 3; i++) {
    final double x = 180 + i * 420.0;
    _node(s, P(x, y1), glyphs[i]);
    _node(s, P(x, y2), glyphs[i]);
    if (i < 2) {
      _stillness(s, P(x + 140, y1 - 130));
      arrow(s, <P>[P(x + 110, y1), P(x + 310, y1)], width: 12, head: 30);
      for (int k = 0; k < 3; k++) {
        s.polyline(
          <P>[
            P(x + 100 + k * 16, y2 - 30 + k * 30),
            P(x + 210 + k * 16, y2 - 30 + k * 30),
          ],
          kIncorrect,
          6,
          opacity: .45,
        );
      }
      arrow(
        s,
        <P>[P(x + 110, y2), P(x + 310, y2)],
        color: kIncorrect,
        width: 12,
        head: 30,
      );
    }
  }
  _stillness(s, const P(1120, y1 - 130));
  checkMarker(s, const P(1330, y1), 56);
  crossMarker(s, const P(1330, y2), 56);
  return s.build();
}

void _profile(Svg s, P c) {
  // Simple head silhouette facing right (the common "speaking" icon).
  String q(double x, double y) => '${_f(c.x + x)} ${_f(c.y + y)}';
  s.path(
    'M ${q(-70, 140)} C ${q(-120, 60)} ${q(-120, -110)} ${q(-10, -130)} '
    'C ${q(60, -135)} ${q(95, -80)} ${q(95, -30)} L ${q(122, 12)} L ${q(98, 24)} '
    'L ${q(104, 42)} L ${q(94, 54)} L ${q(102, 66)} '
    'C ${q(100, 96)} ${q(80, 106)} ${q(55, 106)} L ${q(40, 140)} Z',
    fill: kInk,
  );
}

/// Recitation must move the tongue and lips (audible to oneself); reading
/// only in the mind is not recitation.
String _recitation() {
  final Svg s = _panel();
  _profile(s, const P(300, 300));
  for (int i = 0; i < 3; i++) {
    s.add(
      '<path d="${_arcD(const P(420, 350), 70.0 + i * 70, -40, 40)}" fill="none" '
      'stroke="$kWater" stroke-width="12" stroke-linecap="round"/>',
    );
  }
  checkMarker(s, const P(1250, 300), 56);

  _profile(s, const P(300, 780));
  for (final List<double> b in <List<double>>[
    <double>[470, 680, 30],
    <double>[560, 610, 46],
    <double>[720, 560, 84],
  ]) {
    s.circle(P(b[0], b[1]), b[2], '#FFFFFF');
    s.ring(P(b[0], b[1]), b[2], '#B9B2A4', 6);
  }
  crossMarker(s, const P(1250, 780), 56);
  return s.build();
}

String _arcD(P c, double r, double a0, double a1) {
  final P p0 = P(c.x + r * math.cos(_rad(a0)), c.y + r * math.sin(_rad(a0)));
  final P p1 = P(c.x + r * math.cos(_rad(a1)), c.y + r * math.sin(_rad(a1)));
  return 'M ${_f(p0.x)} ${_f(p0.y)} A ${_f(r)} ${_f(r)} 0 0 1 ${_f(p1.x)} ${_f(p1.y)}';
}

/// Intention is in the heart (obligatory, ✓). Saying it is optional (☆) —
/// shown as optional, never as forbidden and never as required.
String _intention() {
  final Svg s = _panel();
  const P h = P(470, 540);
  s.path(
    'M ${_f(h.x)} ${_f(h.y + 170)} '
    'C ${_f(h.x - 260)} ${_f(h.y + 10)} ${_f(h.x - 200)} ${_f(h.y - 200)} ${_f(h.x)} ${_f(h.y - 90)} '
    'C ${_f(h.x + 200)} ${_f(h.y - 200)} ${_f(h.x + 260)} ${_f(h.y + 10)} ${_f(h.x)} ${_f(h.y + 170)} Z',
    fill: '#C8584A',
    stroke: kHalo,
    w: 10,
  );
  checkMarker(s, const P(640, 360), 60);
  const P b = P(1030, 470);
  s.add(
    '<rect x="${_f(b.x - 190)}" y="${_f(b.y - 120)}" width="380" height="240" rx="70" fill="#FFFFFF" stroke="#B9B2A4" stroke-width="8"/>',
  );
  s.polygon(<P>[
    b + const P(-90, 110),
    b + const P(-150, 210),
    b + const P(-10, 116),
  ], '#FFFFFF');
  for (final double dx in <double>[-80, 0, 80]) {
    s.circle(b + P(dx, 0), 20, '#B9B2A4');
  }
  sunnahMarker(s, const P(1190, 330), 52);
  return s.build();
}

Map<String, String> buildExplainers() => <String, String>{
  'explain_salah_tumaninah': _tumaninah(),
  'explain_salah_recitation_audible': _recitation(),
  'explain_wudu_intention_heart': _intention(),
};
