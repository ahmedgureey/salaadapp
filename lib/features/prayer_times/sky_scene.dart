import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Natural sky states used to teach prayer-time signs (FR-PT-02). These are
/// physical phenomena only; which phase starts or ends a prayer time is
/// reviewed content, not encoded here.
enum SkyPhase {
  night(-1),
  dawn(-0.06),
  sunrise(0.03),
  midday(0.5),
  afternoon(0.66),
  lateAfternoon(0.8),
  sunset(0.985),
  twilight(1.06),
  darkNight(1.3);

  const SkyPhase(this.sunT);

  /// Sun path parameter: 0 = eastern horizon, 0.5 = highest, 1 = western
  /// horizon. Outside [0, 1] the sun is below the horizon.
  final double sunT;

  bool get sunVisible => sunT >= 0 && sunT <= 1;

  String label(AppLocalizations l) => switch (this) {
    SkyPhase.night => l.phaseNight,
    SkyPhase.dawn => l.phaseDawn,
    SkyPhase.sunrise => l.phaseSunrise,
    SkyPhase.midday => l.phaseMidday,
    SkyPhase.afternoon => l.phaseAfternoon,
    SkyPhase.lateAfternoon => l.phaseLateAfternoon,
    SkyPhase.sunset => l.phaseSunset,
    SkyPhase.twilight => l.phaseTwilight,
    SkyPhase.darkNight => l.phaseDarkNight,
  };
}

/// Draws one schematic sky scene: sky colour, horizon, sun, a vertical
/// marker stick and its shadow. Never mirrored: east is always on the left.
/// Contains no text and no human figures.
class SkyScenePainter extends CustomPainter {
  const SkyScenePainter({required this.phase, required this.dark});

  final SkyPhase phase;

  /// True in dark theme: colours are slightly muted.
  final bool dark;

  static const double _maxAltitude = 68 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double horizon = h * 0.72;

    // Sky.
    final (Color top, Color bottom) = _skyColors(phase);
    final Rect sky = Rect.fromLTWH(0, 0, w, horizon);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_mute(top), _mute(bottom)],
        ).createShader(sky),
    );

    // Horizon glows: dawn light in the east, red twilight in the west.
    if (phase == SkyPhase.dawn) {
      _glow(canvas, Offset(0, horizon), w * 0.7, const Color(0xFFF4F1E6));
    } else if (phase == SkyPhase.twilight) {
      _glow(canvas, Offset(w, horizon), w * 0.7, const Color(0xFFD9573B));
    } else if (phase == SkyPhase.sunset || phase == SkyPhase.sunrise) {
      _glow(
        canvas,
        Offset(phase == SkyPhase.sunrise ? 0 : w, horizon),
        w * 0.6,
        const Color(0xFFF2A65A),
      );
    }

    // Stars at night.
    if (phase == SkyPhase.night || phase == SkyPhase.darkNight) {
      final Paint star = Paint()..color = Colors.white.withValues(alpha: 0.8);
      final math.Random rnd = math.Random(7);
      for (int i = 0; i < 28; i++) {
        canvas.drawCircle(
          Offset(rnd.nextDouble() * w, rnd.nextDouble() * horizon * 0.85),
          rnd.nextDouble() * 1.4 + 0.4,
          star,
        );
      }
    }

    // Ground.
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, w, h - horizon),
      Paint()..color = _mute(_groundColor(phase)),
    );

    // Sun.
    final double stickX = w * 0.5;
    final double stickH = h * 0.22;
    if (phase.sunVisible) {
      final double t = phase.sunT;
      final double altitude = _maxAltitude * math.sin(math.pi * t);
      final double cx = w * (0.06 + 0.88 * t);
      final double cy = horizon - (horizon * 0.85) * math.sin(altitude);
      canvas.drawCircle(
        Offset(cx, cy),
        h * 0.07,
        Paint()..color = _mute(const Color(0xFFFFD25E)),
      );

      // Shadow: opposite the sun, length = stick height / tan(altitude).
      final double safeAlt = math.max(altitude, 0.12);
      final double len = math.min(stickH / math.tan(safeAlt), w * 0.45);
      final double dir = t < 0.5 ? 1 : -1; // morning: west; afternoon: east
      final Paint shadow = Paint()
        ..color = Colors.black.withValues(alpha: dark ? 0.45 : 0.28)
        ..strokeWidth = h * 0.025
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(stickX, horizon + 2),
        Offset(stickX + dir * len, horizon + 2),
        shadow,
      );
    }

    // Marker stick (a neutral vertical post).
    canvas.drawLine(
      Offset(stickX, horizon),
      Offset(stickX, horizon - stickH),
      Paint()
        ..color = _mute(const Color(0xFF5B4A36))
        ..strokeWidth = h * 0.02
        ..strokeCap = StrokeCap.round,
    );
  }

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            _mute(color).withValues(alpha: 0.85),
            _mute(color).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  Color _mute(Color c) => dark ? Color.lerp(c, Colors.black, 0.18)! : c;

  static (Color, Color) _skyColors(SkyPhase p) => switch (p) {
    SkyPhase.night ||
    SkyPhase.darkNight => (const Color(0xFF0B1426), const Color(0xFF1B2A44)),
    SkyPhase.dawn => (const Color(0xFF1B2A44), const Color(0xFF5C7391)),
    SkyPhase.sunrise => (const Color(0xFF6D9CC6), const Color(0xFFF3C79A)),
    SkyPhase.midday => (const Color(0xFF4F95D6), const Color(0xFFBFDDF3)),
    SkyPhase.afternoon => (const Color(0xFF5E9BD2), const Color(0xFFD3E4F0)),
    SkyPhase.lateAfternoon => (
      const Color(0xFF6B98C4),
      const Color(0xFFF0DDB8),
    ),
    SkyPhase.sunset => (const Color(0xFF3F5E8C), const Color(0xFFF0A86A)),
    SkyPhase.twilight => (const Color(0xFF1E2C4D), const Color(0xFF7A4A5E)),
  };

  static Color _groundColor(SkyPhase p) => switch (p) {
    SkyPhase.night ||
    SkyPhase.darkNight ||
    SkyPhase.dawn ||
    SkyPhase.twilight => const Color(0xFF2A2F28),
    _ => const Color(0xFFC9B48A),
  };

  @override
  bool shouldRepaint(SkyScenePainter old) =>
      old.phase != phase || old.dark != dark;
}

/// Overview "day arc": the sun's path from the eastern to the western
/// horizon with markers for the sky phases. Purely schematic, no clock.
class DayArcPainter extends CustomPainter {
  const DayArcPainter({
    required this.lineColor,
    required this.markerColor,
    required this.groundColor,
    required this.skyColor,
  });

  final Color lineColor;
  final Color markerColor;
  final Color groundColor;
  final Color skyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double horizon = h * 0.8;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, horizon), Paint()..color = skyColor);
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, w, h - horizon),
      Paint()..color = groundColor,
    );

    final Rect arc = Rect.fromLTRB(
      w * 0.08,
      horizon - h * 0.68,
      w * 0.92,
      horizon + h * 0.68,
    );
    final Paint line = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Dashed arc.
    const int dashes = 36;
    for (int i = 0; i < dashes; i += 2) {
      canvas.drawArc(
        arc,
        math.pi + math.pi * i / dashes,
        math.pi / dashes,
        false,
        line,
      );
    }
    canvas.drawLine(
      Offset(0, horizon),
      Offset(w, horizon),
      line..strokeWidth = 1.5,
    );

    // Markers at the visible sun phases.
    for (final SkyPhase p in <SkyPhase>[
      SkyPhase.sunrise,
      SkyPhase.midday,
      SkyPhase.afternoon,
      SkyPhase.lateAfternoon,
      SkyPhase.sunset,
    ]) {
      final double angle = math.pi + math.pi * p.sunT;
      final Offset c = Offset(
        arc.center.dx + arc.width / 2 * math.cos(angle),
        arc.center.dy + arc.height / 2 * math.sin(angle),
      );
      canvas.drawCircle(
        c,
        p == SkyPhase.midday ? 11 : 8,
        Paint()..color = markerColor,
      );
    }
  }

  @override
  bool shouldRepaint(DayArcPainter old) =>
      old.lineColor != lineColor ||
      old.markerColor != markerColor ||
      old.groundColor != groundColor ||
      old.skyColor != skyColor;
}
