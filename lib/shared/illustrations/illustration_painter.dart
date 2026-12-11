import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';

enum IllustrationKind { search, scan, saved, noResults, offline, emptySaved }

/// Vector scenes on a 300×260 grid. Each scene is a pure function of time
/// `t` (0→1); at t = 1 it is the final, static composition.
class IllustrationPainter extends CustomPainter {
  IllustrationPainter(this.kind, this.progress, this.pal)
    : super(repaint: progress);

  static const aspect = 300 / 260;

  final IllustrationKind kind;
  final Animation<double> progress;
  final AppPalette pal;

  static const _navy = Color(0xFF1B2559);

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 300, size.height / 260);
    final t = progress.value;
    switch (kind) {
      case IllustrationKind.search:
        _search(c, t);
      case IllustrationKind.scan:
        _scan(c, t);
      case IllustrationKind.saved:
        _saved(c, t);
      case IllustrationKind.noResults:
        _noResults(c, t);
      case IllustrationKind.offline:
        _offline(c, t);
      case IllustrationKind.emptySaved:
        _emptySaved(c, t);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(IllustrationPainter old) =>
      old.kind != kind || old.pal != pal;

  // ── Scenes ────────────────────────────────────────────────────────────────

  void _search(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 112, t);

    // Bottle
    final rise = seg(t, .08, .5);
    c.save();
    c.translate(0, (1 - rise) * 30);
    _fade(c, rise, const Rect.fromLTWH(90, 50, 100, 170), () {
      _shadow(c, RRect.fromLTRBR(105, 95, 175, 205, const Radius.circular(16)));
      _fill(
        c,
        RRect.fromLTRBR(105, 95, 175, 205, const Radius.circular(16)),
        AppColors.primary,
      );
      _fill(
        c,
        RRect.fromLTRBR(118, 76, 162, 98, const Radius.circular(6)),
        AppColors.primaryDark,
      );
      _fill(
        c,
        RRect.fromLTRBR(112, 60, 168, 80, const Radius.circular(7)),
        _navy,
      );
      _fill(
        c,
        RRect.fromLTRBR(111, 100, 119, 200, const Radius.circular(4)),
        Colors.white.withValues(alpha: .16),
      );
      final label = RRect.fromLTRBR(
        113,
        122,
        167,
        184,
        const Radius.circular(8),
      );
      _fill(c, label, Colors.white);
      _capsule(
        c,
        const Offset(140, 138),
        26,
        11,
        -.5,
        AppColors.indigo,
        AppColors.mint,
      );
      _fill(
        c,
        RRect.fromLTRBR(121, 154, 159, 159, const Radius.circular(2.5)),
        pal.border,
      );
      _fill(
        c,
        RRect.fromLTRBR(121, 165, 148, 170, const Radius.circular(2.5)),
        pal.border,
      );
    });
    c.restore();

    // Blister
    final slide = seg(t, .2, .6);
    c.save();
    c.translate(222 + (1 - slide) * 50, 180);
    c.rotate(-.28);
    _fade(c, slide, const Rect.fromLTWH(-50, -35, 100, 70), () {
      final r = RRect.fromLTRBR(-46, -30, 46, 30, const Radius.circular(10));
      _shadow(c, r);
      _fill(c, r, pal.surface);
      _stroke(c, r, pal.border, 1.5);
      for (var i = 0; i < 6; i++) {
        final o = Offset(-27.0 + (i % 3) * 27, -13.0 + (i ~/ 3) * 26);
        c.drawCircle(o, 10, Paint()..color = pal.surfaceAlt);
        if (i != 4) {
          _capsule(
            c,
            o,
            13,
            7,
            .6,
            AppColors.primary,
            AppColors.primary.withValues(alpha: .55),
          );
        }
      }
    });
    c.restore();

    // Floating capsules
    final pop = seg(t, .3, .72, Curves.easeOutBack);
    _scaled(c, const Offset(70, 100), pop, () {
      _capsule(
        c,
        const Offset(70, 100),
        54,
        22,
        -.6 - (1 - pop) * 1.2,
        AppColors.indigo,
        Colors.white,
      );
    });
    _scaled(c, const Offset(86, 192), seg(t, .38, .78, Curves.easeOutBack), () {
      _capsule(
        c,
        const Offset(86, 192),
        40,
        17,
        .5,
        AppColors.amber,
        Colors.white,
      );
    });

    // Magnifier
    final m = seg(t, .4, .95);
    final center = Offset.lerp(
      const Offset(244, 62),
      const Offset(180, 150),
      m,
    )!;
    _magnifier(c, center, 34);

    for (final s in [
      (const Offset(112, 56), 7.0),
      (const Offset(234, 96), 5.0),
      (const Offset(48, 150), 4.0),
    ]) {
      _sparkle(
        c,
        s.$1,
        s.$2 * seg(t, .75, 1, Curves.easeOutBack),
        AppColors.amber,
      );
    }
  }

  void _scan(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 108, t);

    final drop = seg(t, 0, .4);
    c.save();
    c.translate(0, (1 - drop) * 24);
    _fade(c, drop, const Rect.fromLTWH(70, 10, 160, 240), () {
      final paper = RRect.fromLTRBR(
        88,
        28,
        212,
        232,
        const Radius.circular(14),
      );
      _shadow(c, paper, blur: 22, dy: 10);
      _fill(c, paper, pal.surface);
      _stroke(c, paper, pal.border, 1.5);
      final fold = Path()
        ..moveTo(186, 28)
        ..lineTo(212, 54)
        ..lineTo(186, 54)
        ..close();
      c.drawPath(fold, Paint()..color = pal.surfaceAlt);
      _text(
        c,
        'Rx',
        const Offset(104, 38),
        24,
        AppColors.indigo,
        FontWeight.w800,
      );
      _fill(
        c,
        RRect.fromLTRBR(144, 50, 176, 54, const Radius.circular(2)),
        pal.border,
      );
    });
    c.restore();

    // Beam position drives highlights.
    final bp = seg(t, .15, .75, Curves.easeInOut);
    final beamY = 60 + bp * 160;
    const rows = [92.0, 120.0, 148.0, 176.0, 204.0];
    const lens = [84.0, 72.0, 90.0, 66.0, 52.0];
    const isDrug = [false, true, true, true, false];
    var drugIndex = 0;
    for (var i = 0; i < rows.length; i++) {
      final y = rows[i];
      final reached = t < .15 ? 0.0 : ((beamY - (y - 14)) / 22).clamp(0.0, 1.0);
      final hl = isDrug[i] ? reached : 0.0;
      final a = drop;
      if (hl > 0) {
        _fill(
          c,
          RRect.fromLTRBR(98, y - 13, 202, y + 13, const Radius.circular(8)),
          AppColors.primary.withValues(alpha: .13 * hl * a),
        );
      }
      const step = 12.0;
      final wave = Path()..moveTo(106, y);
      for (var x = 0.0; x < lens[i]; x += step) {
        wave.quadraticBezierTo(
          106 + x + step / 2,
          y + ((x ~/ step).isEven ? -4 : 4),
          106 + x + step,
          y,
        );
      }
      c.drawPath(
        wave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(
            pal.textMuted.withValues(alpha: .5),
            AppColors.primary,
            hl,
          )!.withValues(alpha: a),
      );
      if (isDrug[i]) {
        final k = seg(
          t,
          .62 + drugIndex * .08,
          .8 + drugIndex * .08,
          Curves.easeOutBack,
        );
        drugIndex++;
        _scaled(c, Offset(194, y), k, () {
          c.drawCircle(Offset(194, y), 8.5, Paint()..color = AppColors.green);
          final ck = Path()
            ..moveTo(190, y)
            ..lineTo(193, y + 3.2)
            ..lineTo(198.5, y - 3);
          c.drawPath(
            ck,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = Colors.white,
          );
        });
      }
    }

    // Beam
    final beamA = t < .15 ? 0.0 : (1 - seg(t, .78, .92));
    if (beamA > 0) {
      final glow = Rect.fromLTRB(84, beamY - 30, 216, beamY);
      c.drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0),
              AppColors.primary.withValues(alpha: .24 * beamA),
            ],
          ).createShader(glow),
      );
      _fill(
        c,
        RRect.fromLTRBR(
          84,
          beamY - 1.5,
          216,
          beamY + 1.5,
          const Radius.circular(2),
        ),
        AppColors.primary.withValues(alpha: beamA),
      );
    }

    // Frame brackets
    final k = seg(t, 0, .4);
    final d = 8 + (1 - k) * 12;
    final br = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary.withValues(alpha: k);
    for (final corner in [
      (Offset(88 - d, 28 - d), 1.0, 1.0),
      (Offset(212 + d, 28 - d), -1.0, 1.0),
      (Offset(88 - d, 232 + d), 1.0, -1.0),
      (Offset(212 + d, 232 + d), -1.0, -1.0),
    ]) {
      final o = corner.$1;
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy + 20 * corner.$3)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx + 20 * corner.$2, o.dy),
        br,
      );
    }
  }

  void _saved(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 112, t);

    const angles = [-.2, .0, .18];
    const dxs = [-40.0, 0.0, 40.0];
    const dys = [8.0, 0.0, 10.0];
    const bands = [AppColors.mint, AppColors.amber, AppColors.primary];
    for (final i in [0, 2, 1]) {
      final p = seg(t, .05 + .12 * i, .5 + .12 * i, Curves.easeOutCubic);
      c.save();
      c.translate(150 + dxs[i] * p, 142 + dys[i] * p + (1 - p) * 26);
      c.rotate(angles[i] * p);
      _fade(c, p, const Rect.fromLTWH(-70, -80, 140, 160), () {
        final r = RRect.fromLTRBR(-52, -66, 52, 66, const Radius.circular(14));
        _shadow(c, r);
        _fill(c, r, pal.surface);
        _stroke(c, r, pal.border, 1.5);
        c.save();
        c.clipRRect(r);
        c.drawRect(
          const Rect.fromLTRB(-52, -66, 52, -26),
          Paint()..color = bands[i],
        );
        c.restore();
        _capsule(
          c,
          const Offset(0, -46),
          30,
          13,
          -.5,
          Colors.white,
          Colors.white.withValues(alpha: .55),
        );
        _fill(
          c,
          RRect.fromLTRBR(-38, -12, 30, -6, const Radius.circular(3)),
          pal.border,
        );
        _fill(
          c,
          RRect.fromLTRBR(-38, 4, 8, 10, const Radius.circular(3)),
          pal.border,
        );
        _fill(
          c,
          RRect.fromLTRBR(-38, 32, 6, 54, const Radius.circular(8)),
          pal.primarySoft,
        );
        if (i == 1)
          _text(
            c,
            'EGP',
            const Offset(-28, 36),
            11,
            AppColors.primary,
            FontWeight.w800,
          );
      });
      c.restore();
    }

    // Heart badge
    final h = seg(t, .55, .9, Curves.easeOutBack);
    _scaled(c, const Offset(204, 86), h, () {
      c.drawCircle(const Offset(204, 86), 25, Paint()..color = pal.surface);
      c.drawCircle(const Offset(204, 86), 21, Paint()..color = AppColors.red);
      c.drawPath(
        _heart(const Offset(204, 87), 22),
        Paint()..color = Colors.white,
      );
    });

    // Cloud with check (works offline)
    final cl = seg(t, .7, 1, Curves.easeOutBack);
    _scaled(c, const Offset(92, 204), cl, () {
      final cloud = Path.combine(
        PathOperation.union,
        Path.combine(
          PathOperation.union,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(76, 204), radius: 14),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(94, 197), radius: 19),
          ),
        ),
        Path.combine(
          PathOperation.union,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(110, 205), radius: 12),
          ),
          Path()..addRRect(
            RRect.fromLTRBR(66, 202, 120, 217, const Radius.circular(8)),
          ),
        ),
      );
      c.drawShadow(cloud, Colors.black.withValues(alpha: .35), 5, false);
      c.drawPath(cloud, Paint()..color = AppColors.indigo);
      c.drawPath(
        Path()
          ..moveTo(86, 205)
          ..lineTo(92, 211)
          ..lineTo(103, 198),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    });
  }

  void _noResults(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 104, t);
    final a = seg(t, 0, .4);
    final tray = RRect.fromLTRBR(82, 142, 218, 208, const Radius.circular(14));
    _fade(c, a, const Rect.fromLTWH(70, 130, 160, 90), () {
      _shadow(c, tray);
      _fill(c, tray, pal.surface);
      _stroke(c, tray, pal.border, 1.5);
      _fill(
        c,
        RRect.fromLTRBR(96, 156, 204, 164, const Radius.circular(4)),
        pal.surfaceAlt,
      );
      _fill(
        c,
        RRect.fromLTRBR(96, 172, 168, 180, const Radius.circular(4)),
        pal.surfaceAlt,
      );
    });
    // dashed capsule outline
    final f = seg(t, .2, .6);
    c.save();
    c.translate(132, 112 - (1 - f) * 14);
    c.rotate(-.5);
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 70, height: 28),
      const Radius.circular(14),
    );
    final dash = Path()..addRRect(rr);
    for (final m in dash.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        c.drawPath(
          m.extractPath(d, math.min(d + 6, m.length)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = pal.textMuted.withValues(alpha: .7 * f),
        );
        d += 11;
      }
    }
    c.restore();
    final m = seg(t, .35, .95);
    _magnifier(
      c,
      Offset.lerp(const Offset(250, 70), const Offset(182, 104), m)!,
      28,
    );
    _sparkle(
      c,
      const Offset(96, 84),
      6 * seg(t, .7, 1, Curves.easeOutBack),
      AppColors.amber,
    );
    _sparkle(
      c,
      const Offset(222, 168),
      4 * seg(t, .8, 1, Curves.easeOutBack),
      AppColors.primary,
    );
  }

  void _offline(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 104, t);
    const center = Offset(150, 176);
    for (var i = 0; i < 3; i++) {
      final k = seg(t, .1 + i * .14, .4 + i * .14);
      final r = 30.0 + i * 28;
      c.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi * .8,
        math.pi * .6,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = pal.textMuted.withValues(alpha: .55 * k),
      );
    }
    c.drawCircle(
      center,
      8 * seg(t, 0, .3),
      Paint()..color = pal.textMuted.withValues(alpha: .7),
    );
    // slash
    final s = seg(t, .55, .9);
    final from = const Offset(98, 84);
    final to = Offset.lerp(from, const Offset(204, 196), s)!;
    final halo = Paint()
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = pal.background;
    c.drawLine(from, to, halo);
    c.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = AppColors.amber,
    );
  }

  void _emptySaved(Canvas c, double t) {
    _disc(c, const Offset(150, 135), 104, t);
    final a = seg(t, 0, .4);
    final r = RRect.fromLTRBR(88, 62, 212, 208, const Radius.circular(22));
    final path = Path()..addRRect(r);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        c.drawPath(
          m.extractPath(d, math.min(d + 8, m.length)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = pal.textMuted.withValues(alpha: .6 * a),
        );
        d += 15;
      }
    }
    final h = seg(t, .25, .7, Curves.easeOutBack);
    _scaled(c, const Offset(150, 124), h, () {
      c.drawPath(
        _heart(const Offset(150, 126), 46),
        Paint()..color = AppColors.primary.withValues(alpha: .14),
      );
      c.drawPath(
        _heart(const Offset(150, 126), 46),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.primary,
      );
    });
    final cap = seg(t, .5, .9, Curves.easeOutBack);
    _scaled(c, const Offset(150, 184), cap, () {
      _capsule(
        c,
        const Offset(150, 184),
        40,
        16,
        -.4,
        AppColors.indigo,
        AppColors.mint,
      );
    });
  }

  // ── Primitives ────────────────────────────────────────────────────────────

  static double seg(
    double t,
    double a,
    double b, [
    Curve curve = Curves.easeOutCubic,
  ]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  void _disc(Canvas c, Offset center, double r, double t) {
    final k = seg(t, 0, .35);
    c.drawCircle(
      center,
      r * (.85 + .15 * k),
      Paint()..color = pal.primarySoft.withValues(alpha: k),
    );
  }

  void _fade(Canvas c, double a, Rect bounds, VoidCallback draw) {
    if (a >= 1) return draw();
    if (a <= 0) return;
    c.saveLayer(bounds, Paint()..color = Colors.white.withValues(alpha: a));
    draw();
    c.restore();
  }

  void _scaled(Canvas c, Offset origin, double k, VoidCallback draw) {
    if (k <= 0) return;
    c.save();
    c.translate(origin.dx, origin.dy);
    c.scale(k);
    c.translate(-origin.dx, -origin.dy);
    draw();
    c.restore();
  }

  void _fill(Canvas c, RRect r, Color color) =>
      c.drawRRect(r, Paint()..color = color);

  void _stroke(Canvas c, RRect r, Color color, double w) => c.drawRRect(
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = color,
  );

  void _shadow(Canvas c, RRect r, {double blur = 16, double dy = 8}) =>
      c.drawRRect(
        r.shift(Offset(0, dy)),
        Paint()
          ..color = _navy.withValues(alpha: .16)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
      );

  void _capsule(
    Canvas c,
    Offset center,
    double length,
    double thick,
    double angle,
    Color a,
    Color b,
  ) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);
    final r = Radius.circular(thick / 2);
    final full = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: length, height: thick),
      r,
    );
    c.save();
    c.clipRRect(full);
    c.drawRect(
      Rect.fromLTRB(-length / 2, -thick / 2, 0, thick / 2),
      Paint()..color = a,
    );
    c.drawRect(
      Rect.fromLTRB(0, -thick / 2, length / 2, thick / 2),
      Paint()..color = b,
    );
    c.drawRect(
      Rect.fromLTWH(-length / 2, -thick / 2 + thick * .16, length, thick * .16),
      Paint()..color = Colors.white.withValues(alpha: .22),
    );
    c.restore();
    c.restore();
  }

  void _magnifier(Canvas c, Offset center, double r) {
    const dir = Offset(.7071, .7071);
    final start = center + dir * r;
    final end = center + dir * (r + 46);
    c.drawLine(
      start,
      end,
      Paint()
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..color = _navy,
    );
    c.drawCircle(
      center,
      r,
      Paint()..color = Colors.white.withValues(alpha: .28),
    );
    c.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = _navy,
    );
    c.drawArc(
      Rect.fromCircle(center: center, radius: r - 9),
      math.pi * 1.05,
      math.pi * .35,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: .75),
    );
  }

  void _sparkle(Canvas c, Offset o, double r, Color color) {
    if (r <= 0) return;
    final p = Path()
      ..moveTo(o.dx, o.dy - r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
    c.drawPath(p, Paint()..color = color);
  }

  Path _heart(Offset o, double size) {
    final s = size / 2;
    final x = o.dx, y = o.dy;
    return Path()
      ..moveTo(x, y + s * .92)
      ..cubicTo(
        x - s * 1.5,
        y - s * .1,
        x - s * .7,
        y - s * 1.2,
        x,
        y - s * .45,
      )
      ..cubicTo(
        x + s * .7,
        y - s * 1.2,
        x + s * 1.5,
        y - s * .1,
        x,
        y + s * .92,
      )
      ..close();
  }

  void _text(
    Canvas c,
    String s,
    Offset o,
    double size,
    Color color,
    FontWeight w,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: w,
          fontFamily: 'Jakarta',
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o);
  }
}
