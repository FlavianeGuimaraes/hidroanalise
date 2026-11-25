// lib/ui/widgets/profile_and_simulation.dart
// Perfil litológico do poço + simulação no tempo (bombeamento e recuperação).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/format.dart';
import '../../domain/camadas.dart';
import '../../domain/hydro_calc.dart';
import '../../domain/poco.dart';
import '../report/relatorio_pdf.dart';
import 'common.dart';

// ---------------------------------------------------------------- cores
const _panel = Color(0xFF0F1829);
const _water1 = Color(0xFF7FB8FF);
const _water2 = Color(0xFF2F7BF6);
const _cyan = Color(0xFF22D3EE);
const _muted = Color(0xFF93A2B8);

Color _corLit(String t) {
  switch (t) {
    case 'Solo / aterro':
      return const Color(0xFFC8A26B);
    case 'Areia':
      return const Color(0xFFE3CE8F);
    case 'Arenito':
      return const Color(0xFFD8B070);
    case 'Siltito':
      return const Color(0xFFB7A58C);
    case 'Argila':
      return const Color(0xFFC56E3D);
    case 'Saprolito (rocha alterada)':
      return const Color(0xFFA89A82);
    case 'Rocha fraturada / cristalina':
      return const Color(0xFF8791A0);
    case 'Calcário':
      return const Color(0xFFD9D6C8);
    case 'Cascalho / conglomerado':
      return const Color(0xFFB59E7A);
    default:
      return const Color(0xFF9AA0A8);
  }
}

List<Camada> camadasEfetivas(List<Camada> l, double depth) {
  final v = l
      .where((c) => c.de != null && c.ate != null && c.ate! > c.de!)
      .toList()
    ..sort((a, b) => a.de!.compareTo(b.de!));
  if (v.isNotEmpty) return v;
  // perfil ilustrativo quando nada foi informado
  final cuts = [0.0, depth * .08, depth * .24, depth * .5, depth];
  const tipos = [
    'Solo / aterro',
    'Argila',
    'Saprolito (rocha alterada)',
    'Rocha fraturada / cristalina'
  ];
  return [
    for (var i = 0; i < 4; i++)
      Camada(tipo: tipos[i], nome: tipos[i], de: cuts[i], ate: cuts[i + 1])
  ];
}

double _niceStep(double depth) {
  for (final s in [5.0, 10.0, 20.0, 25.0, 50.0, 100.0, 200.0]) {
    if (depth / s <= 6) return s;
  }
  return 500;
}

// ------------------------------------------------------------ utilitários
void _text(Canvas c, String t, Offset p,
    {double size = 10,
    Color color = Colors.white,
    bool bold = false,
    TextAlign align = TextAlign.left,
    double maxWidth = 200,
    int maxLines = 1,
    bool centerY = true}) {
  final tp = TextPainter(
    text: TextSpan(
        text: t,
        style: TextStyle(
            fontSize: size,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            height: 1.15)),
    textAlign: align,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  var dx = p.dx;
  if (align == TextAlign.right) dx = p.dx - tp.width;
  if (align == TextAlign.center) dx = p.dx - tp.width / 2;
  tp.paint(c, Offset(dx, centerY ? p.dy - tp.height / 2 : p.dy));
}

void _dashed(Canvas c, Path p, Paint paint, double on, double off) {
  for (final m in p.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      c.drawPath(m.extractPath(d, math.min(d + on, m.length)), paint);
      d += on + off;
    }
  }
}

void _tag(Canvas c, String t, Offset anchor, Color border,
    {bool rightAligned = false}) {
  final tp = TextPainter(
    text: TextSpan(
        text: t,
        style: const TextStyle(
            fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w700)),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = tp.width + 12, h = tp.height + 5;
  final left = rightAligned ? anchor.dx - w : anchor.dx;
  final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, anchor.dy - h / 2, w, h), Radius.circular(h / 2));
  c.drawRRect(r, Paint()..color = const Color(0xE60B1220));
  c.drawRRect(
      r,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2);
  tp.paint(c, Offset(left + 6, anchor.dy - tp.height / 2));
}

// ------------------------------------------------------- desenho do poço
class WellPainter extends CustomPainter {
  WellPainter({
    required this.layers,
    required this.depth,
    required this.ne,
    required this.nd,
    required this.pumpH,
    required this.crivo,
    required this.pumping,
    required this.recovering,
    required this.clock,
  });

  final List<Camada> layers;
  final double depth, ne, nd, clock;
  final double? pumpH, crivo;
  final bool pumping, recovering;

  @override
  void paint(Canvas c, Size size) {
    final W = size.width, H = size.height;
    c.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
        Paint()..color = _panel);

    final bx0 = W * .13, bx1 = W * .60;
    final top = H * .07, bot = H * .94, ph = bot - top;
    double y(double d) => top + (d / depth).clamp(0.0, 1.0) * ph;
    final cx = (bx0 + bx1) / 2;
    final casW = W * .055;
    final block = Rect.fromLTRB(bx0, top, bx1, bot);

    // ---- camadas (recortadas no bloco)
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(block, const Radius.circular(6)));
    // fundo = "sem informação" (hachurado)
    c.drawRect(block, Paint()..color = const Color(0xFF2A3446));
    final hp = Paint()
      ..color = const Color(0x33FFFFFF)
      ..strokeWidth = 1;
    for (var x = bx0 - ph; x < bx1; x += 9) {
      c.drawLine(Offset(x, bot), Offset(x + ph, top), hp);
    }
    for (final l in layers) {
      final r = Rect.fromLTRB(bx0, y(l.de!), bx1, y(math.min(l.ate!, depth)));
      if (r.height <= 0) continue;
      c.drawRect(r, Paint()..color = _corLit(l.tipo));
      _pattern(c, r, l.tipo);
      c.drawLine(
          Offset(bx0, r.top),
          Offset(bx1, r.top),
          Paint()
            ..color = const Color(0x55000000)
            ..strokeWidth = .8);
    }
    // zona saturada (abaixo do NE)
    c.drawRect(Rect.fromLTRB(bx0, y(ne), bx1, bot),
        Paint()..color = const Color(0x4D2F7BF6));

    // cone de rebaixamento
    final sw = nd - ne;
    if (sw > 0.01) {
      final rw = casW / 2 + 3, R = (bx1 - bx0) / 2 - 3;
      final fill = Path()..moveTo(cx - rw, y(ne));
      final lp = Path()..moveTo(cx - rw, y(nd));
      final rp = Path()..moveTo(cx + rw, y(nd));
      final ptsL = <Offset>[], ptsR = <Offset>[];
      for (var k = 0; k <= 40; k++) {
        final r = rw + (R - rw) * k / 40;
        final fr = math.log(r / rw) / math.log(R / rw);
        final yy = y(ne + sw * (1 - fr));
        ptsL.add(Offset(cx - r, yy));
        ptsR.add(Offset(cx + r, yy));
        lp.lineTo(cx - r, yy);
        rp.lineTo(cx + r, yy);
      }
      fill.lineTo(cx - rw, y(nd));
      for (final p in ptsL) {
        fill.lineTo(p.dx, p.dy);
      }
      fill.lineTo(cx - R, y(ne));
      fill.close();
      final fillR = Path()
        ..moveTo(cx + rw, y(ne))
        ..lineTo(cx + rw, y(nd));
      for (final p in ptsR) {
        fillR.lineTo(p.dx, p.dy);
      }
      fillR.lineTo(cx + R, y(ne));
      fillR.close();
      final dr = Paint()..color = const Color(0x40000000);
      c.drawPath(fill, dr);
      c.drawPath(fillR, dr);
      final st = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      _dashed(c, lp, st, 5, 4);
      _dashed(c, rp, st, 5, 4);
    }
    // linha do NE
    _dashed(
        c,
        Path()
          ..moveTo(bx0, y(ne))
          ..lineTo(bx1, y(ne)),
        Paint()
          ..color = const Color(0xCCFFFFFF)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
        2,
        3);
    // superfície da água ondulando (sempre animada)
    final wave = Path()..moveTo(bx0, y(ne));
    for (var x = bx0; x <= bx1; x += 3) {
      wave.lineTo(x, y(ne) + math.sin(x / 9 + clock * 2.6) * 1.8);
    }
    c.drawPath(
        wave,
        Paint()
          ..color = const Color(0xFFBFE3FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6);
    // bolhas subindo na zona saturada
    final bub = Paint()..color = const Color(0x66FFFFFF);
    final zh = bot - y(ne);
    if (zh > 10) {
      for (var i = 0; i < 9; i++) {
        final u = (clock * (.08 + (i % 3) * .03) + i * .113) % 1.0;
        final bx = bx0 + 8 + ((i * 53) % 100) / 100 * (bx1 - bx0 - 16);
        if ((bx - cx).abs() < casW) continue;
        c.drawCircle(Offset(bx, bot - zh * u), 1.4 + (i % 3) * .5, bub);
      }
    }
    c.restore();
    c.drawRRect(
        RRect.fromRectAndRadius(block, const Radius.circular(6)),
        Paint()
          ..color = const Color(0x66FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);

    // ---- terreno
    c.drawLine(
        Offset(bx0 - 2, top),
        Offset(bx1 + 2, top),
        Paint()
          ..color = const Color(0xFF3DA35D)
          ..strokeWidth = 4);
    _text(c, 'TERRENO', Offset(bx0 + 2, top - 8), size: 8.5, color: _muted);

    // ---- escala de profundidade
    _text(c, 'm', Offset(bx0 - 6, top - 8),
        size: 8.5, color: _muted, align: TextAlign.right);
    final step = _niceStep(depth);
    for (var d = 0.0; d <= depth + .001; d += step) {
      _text(c, d.toStringAsFixed(0), Offset(bx0 - 6, y(d)),
          size: 8.5, color: _muted, align: TextAlign.right);
    }
    _text(c, 'FUNDO · ${depth.toStringAsFixed(0)} m', Offset(bx0, bot + 8),
        size: 8, color: _muted);

    // ---- revestimento
    final wall =
        Rect.fromLTRB(cx - casW / 2 - 3, y(0) - 4, cx + casW / 2 + 3, bot);
    c.drawRect(wall, Paint()..color = const Color(0xFFB8C2D0));
    final inner = Rect.fromLTRB(cx - casW / 2, y(0) - 4, cx + casW / 2, bot);
    c.drawRect(inner, Paint()..color = const Color(0xFF0B1220));
    final wTop = y(nd);
    c.drawRect(
        Rect.fromLTRB(inner.left, wTop, inner.right, bot),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_water1, _water2])
              .createShader(Rect.fromLTRB(inner.left, wTop, inner.right, bot)));
    // filtro (crivo)
    if (crivo != null && crivo! < depth) {
      final fy = y(crivo!);
      c.drawRect(Rect.fromLTRB(wall.left, fy, wall.right, bot),
          Paint()..color = const Color(0xE6E0B84C));
      final fl = Paint()
        ..color = const Color(0x99000000)
        ..strokeWidth = 1;
      for (var yy = fy + 3; yy < bot; yy += 4) {
        c.drawLine(Offset(wall.left, yy), Offset(wall.right, yy), fl);
      }
      c.drawRect(Rect.fromLTRB(inner.left, fy, inner.right, bot),
          Paint()..color = const Color(0x00000000));
      c.drawRect(
          Rect.fromLTRB(
              inner.left + 1, math.max(fy, wTop), inner.right - 1, bot),
          Paint()
            ..shader = const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_water1, _water2])
                .createShader(
                    Rect.fromLTRB(inner.left, wTop, inner.right, bot)));
    }
    // cabeçote
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - casW, y(0) - 10, casW * 2, 6),
            const Radius.circular(2)),
        Paint()..color = const Color(0xFF8A96A8));

    // ---- tubo edutor e bomba
    if (pumpH != null && pumpH! > 0 && pumpH! < depth) {
      final py = y(pumpH!);
      c.drawLine(
          Offset(cx, y(0) - 4),
          Offset(cx, py),
          Paint()
            ..color = const Color(0xFFD7DEE8)
            ..strokeWidth = 1.8);
      final bh = ph * .06;
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - casW * .38, py, casW * .76, bh),
              const Radius.circular(3)),
          Paint()..color = const Color(0xFF14305E));
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - casW * .38, py, casW * .76, bh),
              const Radius.circular(3)),
          Paint()
            ..color = const Color(0xFF9FB8E8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
    }

    // ---- fluxo (bombeamento)
    if (pumping && crivo != null && crivo! < depth) {
      final fy0 = y(crivo!), fy1 = bot;
      final fmid = (fy0 + fy1) / 2;
      final R = (bx1 - bx0) / 2 - 6;
      final dot = Paint()..color = const Color(0xF2FFFFFF);
      for (var i = 0; i < 6; i++) {
        final u = (clock * .45 + i * .17) % 1.0;
        final side = i.isEven ? -1.0 : 1.0;
        final yy = fmid + (i - 2.5) * ph * .022;
        c.drawCircle(
            Offset(cx + side * R * (1 - u) * .95 + side * casW * .6, yy),
            2.2,
            dot);
      }
      final top0 = pumpH != null ? y(pumpH!) + ph * .06 : wTop;
      for (var i = 0; i < 4; i++) {
        final u = (clock * .55 + i * .25) % 1.0;
        final yy = fy0 - (fy0 - top0) * u;
        if (yy > wTop) {
          c.drawCircle(
              Offset(cx + (i.isEven ? -1 : 1) * casW * .18, yy), 1.7, dot);
        }
      }
    }
    // ---- recuperação (setas subindo)
    if (recovering && nd - ne > .01) {
      final ap = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (var k = 0; k < 3; k++) {
        final u = (clock * .5 + k / 3) % 1.0;
        final ay = y(nd) + (bot - y(nd)) * .35 * (1 - u);
        ap.color = Color.fromRGBO(159, 208, 255, 1 - u);
        c.drawPath(
            Path()
              ..moveTo(cx - 3.5, ay + 4)
              ..lineTo(cx, ay)
              ..lineTo(cx + 3.5, ay + 4),
            ap);
      }
    }

    // ---- cota do rebaixamento (s)
    if (nd - ne > .01) {
      final ax = bx0 + 10;
      final pa = Paint()
        ..color = _cyan
        ..strokeWidth = 1.5;
      c.drawLine(Offset(ax, y(ne)), Offset(ax, y(nd)), pa);
      c.drawLine(Offset(ax - 3, y(ne) + 4), Offset(ax, y(ne)), pa);
      c.drawLine(Offset(ax + 3, y(ne) + 4), Offset(ax, y(ne)), pa);
      c.drawLine(Offset(ax - 3, y(nd) - 4), Offset(ax, y(nd)), pa);
      c.drawLine(Offset(ax + 3, y(nd) - 4), Offset(ax, y(nd)), pa);
      _text(c, 's', Offset(ax + 5, (y(ne) + y(nd)) / 2),
          size: 10, color: _cyan, bold: true);
    }

    // ---- etiquetas
    _tag(c, 'NE ${ne.toStringAsFixed(1)} m', Offset(bx1 - 4, y(ne)),
        Colors.white,
        rightAligned: true);
    var ndY = y(nd);
    if ((ndY - y(ne)).abs() < 15) ndY = y(ne) + 15;
    _tag(c, 'ND ${nd.toStringAsFixed(1)} m', Offset(bx1 - 4, ndY), _cyan,
        rightAligned: true);
    if (pumpH != null && pumpH! > 0 && pumpH! < depth) {
      _tag(c, 'Bomba ${pumpH!.toStringAsFixed(1)} m',
          Offset(bx0 + 6, y(pumpH!)), const Color(0xFF6FA0FF));
    }
    if (crivo != null && crivo! < depth) {
      _tag(
          c,
          'Filtro ${crivo!.toStringAsFixed(0)}–${depth.toStringAsFixed(0)} m',
          Offset(bx0 + 6, y(crivo!) + 12),
          const Color(0xFFE0B84C));
    }

    // ---- nomes das camadas (à direita)
    final lx = bx1 + 14, lw = W - lx - 6;
    for (final l in layers) {
      final y0 = y(l.de!), y1 = y(math.min(l.ate!, depth));
      c.drawLine(
          Offset(bx1 + 6, y0 + 1),
          Offset(bx1 + 6, y1 - 1),
          Paint()
            ..color = const Color(0x99FFFFFF)
            ..strokeWidth = 1);
      final mid = (y0 + y1) / 2;
      final nome = l.nome.isEmpty ? l.tipo : l.nome;
      final rng =
          '(${l.de!.toStringAsFixed(1)} – ${l.ate!.toStringAsFixed(1)} m)';
      if (y1 - y0 > 26) {
        _text(c, nome, Offset(lx, mid - 7),
            size: 9.5, bold: true, maxWidth: lw);
        _text(c, rng, Offset(lx, mid + 6),
            size: 8.5, color: _muted, maxWidth: lw);
      } else {
        _text(c, nome, Offset(lx, mid), size: 8.5, bold: true, maxWidth: lw);
      }
    }
  }

  void _pattern(Canvas c, Rect r, String tipo) {
    final p = Paint()
      ..color = const Color(0x40000000)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    switch (tipo) {
      case 'Argila':
        for (var y = r.top + 5; y < r.bottom; y += 7) {
          c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
        }
        break;
      case 'Rocha fraturada / cristalina':
      case 'Saprolito (rocha alterada)':
        for (var x = r.left - r.height; x < r.right; x += 10) {
          c.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), p);
        }
        if (tipo.startsWith('Rocha')) {
          for (var x = r.left; x < r.right + r.height; x += 10) {
            c.drawLine(Offset(x, r.bottom), Offset(x - r.height, r.top), p);
          }
        }
        break;
      case 'Calcário':
        for (var y = r.top + 6; y < r.bottom; y += 8) {
          c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
          var off = ((y - r.top) ~/ 8).isEven ? 0.0 : 8.0;
          for (var x = r.left + off; x < r.right; x += 16) {
            c.drawLine(Offset(x, y), Offset(x, math.min(y + 8, r.bottom)), p);
          }
        }
        break;
      case 'Cascalho / conglomerado':
        for (var y = r.top + 5; y < r.bottom; y += 9) {
          for (var x = r.left + 4 + ((y ~/ 9) % 2) * 5; x < r.right; x += 11) {
            c.drawCircle(Offset(x, y), 2.4, p);
          }
        }
        break;
      default:
        final d = Paint()..color = const Color(0x4D000000);
        for (var y = r.top + 4; y < r.bottom; y += 7) {
          for (var x = r.left + 3 + ((y ~/ 7) % 2) * 4; x < r.right; x += 8) {
            c.drawCircle(Offset(x, y), .9, d);
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant WellPainter o) => true;
}

// ------------------------------------------------- gráfico s × tempo
class ChartPainter extends CustomPainter {
  ChartPainter({
    required this.tp,
    required this.tau,
    required this.sf,
    required this.hist,
    required this.th,
    required this.s,
    required this.tStop,
    required this.ativo,
  });
  final double tp, tau, sf, th, s, tStop;
  final List<Offset> hist;
  final bool ativo;

  @override
  void paint(Canvas c, Size size) {
    final W = size.width, H = size.height;
    c.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
        Paint()..color = _panel);
    const l = 44.0, r = 12.0, t = 14.0, b = 30.0;
    final pw = W - l - r, ph = H - t - b;
    final xmax = math.max(tp * 2, th * 1.04);
    final ymax = math.max(sf, .1) * 1.08;
    double X(double v) => l + v / xmax * pw;
    double Y(double v) => t + v / ymax * ph;
    final grid = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1;
    for (final k in [0, .25, .5, .75, 1]) {
      final v = k * xmax;
      c.drawLine(Offset(X(v), t), Offset(X(v), t + ph), grid);
      _text(c, v.toStringAsFixed(v < 10 ? 1 : 0), Offset(X(v), H - 14),
          size: 9, color: _muted, align: TextAlign.center);
    }
    for (final k in [0, .5, 1]) {
      final v = k * sf;
      c.drawLine(Offset(l, Y(v)), Offset(l + pw, Y(v)), grid);
      _text(c, v.toStringAsFixed(1), Offset(l - 5, Y(v)),
          size: 9, color: _muted, align: TextAlign.right);
    }
    // curva esperada (tracejada)
    final th0 = Path();
    for (var k = 0; k <= 40; k++) {
      final x = tp * k / 40;
      final yv = sf * (1 - math.exp(-x / tau));
      if (k == 0) {
        th0.moveTo(X(x), Y(yv));
      } else {
        th0.lineTo(X(x), Y(yv));
      }
    }
    _dashed(
        c,
        th0,
        Paint()
          ..color = _muted
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
        3,
        3);
    if (tStop > 0) {
      _dashed(
          c,
          Path()
            ..moveTo(X(tStop), t)
            ..lineTo(X(tStop), t + ph),
          Paint()
            ..color = const Color(0xFFE0B84C)
            ..style = PaintingStyle.stroke,
          3,
          3);
      _text(c, 'bomba desligada', Offset(X(tStop) + 3, t + 9),
          size: 9, color: const Color(0xFFE0B84C));
    }
    if (hist.length > 1) {
      final tr = Path()..moveTo(X(hist.first.dx), Y(hist.first.dy));
      for (final h in hist.skip(1)) {
        tr.lineTo(X(h.dx), Y(h.dy));
      }
      c.drawPath(
          tr,
          Paint()
            ..color = _cyan
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round);
    }
    if (ativo || hist.length > 1) {
      c.drawCircle(Offset(X(th), Y(s)), 3.8, Paint()..color = Colors.white);
      c.drawCircle(
          Offset(X(th), Y(s)),
          3.8,
          Paint()
            ..color = _cyan
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
    _text(c, 'tempo (h)', Offset(l + pw / 2, H - 3),
        size: 9.5, color: _muted, align: TextAlign.center);
    c.save();
    c.translate(10, t + ph / 2);
    c.rotate(-math.pi / 2);
    _text(c, 'rebaixamento s (m)', Offset.zero,
        size: 9.5, color: _muted, align: TextAlign.center);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant ChartPainter o) => true;
}

// ----------------------------------------------------------- o widget
enum _Fase { parado, bombeando, recuperando, recuperado }

class ProfileAndSimulation extends StatefulWidget {
  const ProfileAndSimulation(
      {super.key, required this.poco, required this.analysis});
  final Poco poco;
  final Analysis analysis;

  @override
  State<ProfileAndSimulation> createState() => _ProfileAndSimulationState();
}

class _ProfileAndSimulationState extends State<ProfileAndSimulation>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _clock = 0;

  _Fase _fase = _Fase.parado;
  double _th = 0, _s = 0, _s0 = 0, _tStop = 0, _tPump = 0, _sBase = 0;
  double _speed = 1;
  final _hist = <Offset>[];
  late double _q; // vazão simulada (m³/h)

  Poco get _p => widget.poco;
  double get _ne => _p.ne ?? 0;
  double get _depth => (_p.depth ?? 100) <= 0 ? 100 : _p.depth!;
  double get _tp => math.max(_p.n('pumpTime') ?? 24, .1);
  double get _tau => _tp / 4;
  double get _sf {
    final tf = _p.testFlow ?? 0;
    return tf > 0 ? widget.analysis.s * _q / tf : widget.analysis.s;
  }

  @override
  void initState() {
    super.initState();
    _q = _p.testFlow ?? 10;
    _ticker = createTicker(_tick)
      ..start(); // relógio sempre ativo (ondas e bolhas)
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _kick() {
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration el) {
    final dt = math.min((el - _last).inMicroseconds / 1e6, .1);
    _last = el;
    _clock += dt;
    if (_fase == _Fase.bombeando || _fase == _Fase.recuperando) {
      _th += dt * (_tp / 8) * _speed;
      if (_fase == _Fase.bombeando) {
        final e = math.exp(-(_th - _tPump) / _tau);
        _s = _sf * (1 - e) + _sBase * e;
      } else {
        _s = _s0 * math.exp(-(_th - _tStop) / _tau);
        if (_s < .003 * math.max(_sf, 1)) {
          _s = 0;
          _fase = _Fase.recuperado;
        }
      }
      _hist.add(Offset(_th, _s));
      if (_hist.length > 1500) _hist.removeRange(1, 3);
    }
    setState(() {});
  }

  void _iniciar() {
    if (_fase == _Fase.parado || _fase == _Fase.recuperado) {
      _th = 0;
      _s = 0;
      _tStop = 0;
      _hist
        ..clear()
        ..add(const Offset(0, 0));
    }
    _sBase = _s;
    _tPump = _th;
    _tStop = 0;
    _fase = _Fase.bombeando;
    _kick();
    setState(() {});
  }

  void _desligar() {
    _s0 = _s;
    _tStop = _th;
    _fase = _Fase.recuperando;
    _kick();
    setState(() {});
  }

  void _reiniciar() {
    _fase = _Fase.parado;
    _th = 0;
    _s = 0;
    _tStop = 0;
    _hist.clear();
    setState(() {});
  }

  String get _rotulo {
    switch (_fase) {
      case _Fase.parado:
        return 'Pronto para iniciar';
      case _Fase.bombeando:
        return _th >= _tp
            ? 'Bombeando (regime próximo ao permanente)'
            : 'Bombeando — nível descendo';
      case _Fase.recuperando:
        return 'Bomba desligada — nível recuperando';
      case _Fase.recuperado:
        return 'Nível recuperado ao estático';
    }
  }

  String _tempo(double h) => h < 1
      ? '${(h * 60).toStringAsFixed(0)} min'
      : '${h.toStringAsFixed(1)} h';

  @override
  Widget build(BuildContext context) {
    final depth = _depth;
    final ativo = _fase != _Fase.parado;
    final sNow = ativo ? _s : _sf;
    final nd = _ne + sNow;
    final layers = camadasEfetivas(_p.layers, depth);
    final pumpH = _p.pumpHeight;
    final muted = Theme.of(context).hintColor;
    final submersa = pumpH != null && pumpH > nd;
    final maxQ = math.max(_p.testFlow ?? 10, _p.reqFlow ?? 10) * 1.6;

    final tipos = <String>{for (final l in layers) l.tipo};

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Perfil litológico do poço',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(
          'Camadas do subsolo (editáveis na etapa Camadas), cone de rebaixamento, filtro e bomba.',
          style: TextStyle(color: muted, fontSize: 12.5, height: 1.4)),
      const SizedBox(height: 10),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: AspectRatio(
            aspectRatio: 420 / 470,
            child: CustomPaint(
              painter: WellPainter(
                layers: layers,
                depth: depth,
                ne: _ne,
                nd: nd,
                pumpH: pumpH,
                crivo: _p.n('crivo'),
                pumping: _fase == _Fase.bombeando && _s > .005,
                recovering: _fase == _Fase.recuperando && _s > .01,
                clock: _clock,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 6, children: [
        Chip(label: Text('Rebaixamento ${fmt(sNow)} m')),
        Chip(label: Text('ND ${fmt(nd)} m')),
        if (pumpH != null)
          Chip(
              label: Text(submersa
                  ? 'Bomba submersa ✓ (folga ${fmt(pumpH - nd, 1)} m)'
                  : 'Bomba acima do ND ✗'),
              backgroundColor:
                  submersa ? const Color(0x3322C55E) : const Color(0x33EF4444)),
      ]),
      const SizedBox(height: 6),
      Text('Vazão simulada: ${fmt(_q, 1)} m³/h',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      SliderTheme(
        data: SliderTheme.of(context).copyWith(
            activeTrackColor: _cyan,
            thumbColor: _cyan,
            inactiveTrackColor: const Color(0x33FFFFFF),
            overlayColor: const Color(0x2222D3EE)),
        child: Slider(
          min: 0,
          max: maxQ <= 0 ? 10 : maxQ,
          value: _q.clamp(0, maxQ <= 0 ? 10 : maxQ).toDouble(),
          onChanged: (v) => setState(() => _q = v),
        ),
      ),
      Text(
          '💧 Arraste a vazão para ver o cone se aprofundar, ou use a simulação no tempo abaixo para ver o nível descer e subir.',
          style: TextStyle(color: muted, fontSize: 12, height: 1.4)),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 6, children: [
        for (final t in tipos) _leg(_corLit(t), t),
        _leg(_water2, 'Zona saturada (água)'),
        _leg(const Color(0xFFE0B84C), 'Filtro (crivo)'),
        _leg(const Color(0xFF14305E), 'Bomba submersa'),
      ]),
      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 8),
      const Text('⏱ Simulação no tempo',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(
          'Veja o nível d\'água descer durante o bombeamento e subir na recuperação, depois que a bomba é desligada. A duração segue o "tempo de bombeamento" (${fmt(_tp, 1)} h).',
          style: TextStyle(color: muted, fontSize: 12.5, height: 1.4)),
      const SizedBox(height: 10),
      if (_fase == _Fase.bombeando)
        PrimaryButton('Desligar bomba (recuperação)', _desligar)
      else if (_fase == _Fase.recuperando)
        PrimaryButton('Voltar a bombear', _iniciar)
      else
        PrimaryButton('Iniciar bombeamento', _iniciar),
      const SizedBox(height: 10),
      Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _reiniciar,
              icon: const Icon(Icons.refresh, color: _cyan, size: 18),
              label: const Text('Reiniciar', style: TextStyle(color: _cyan)),
              style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _cyan)),
            ),
            SegmentedButton<double>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: const Color(0x3322D3EE),
                  selectedForegroundColor: _cyan),
              segments: const [
                ButtonSegment(value: 1, label: Text('1×')),
                ButtonSegment(value: 2, label: Text('2×')),
                ButtonSegment(value: 4, label: Text('4×')),
              ],
              selected: {_speed},
              onSelectionChanged: (s) => setState(() => _speed = s.first),
            ),
          ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 6, children: [
        Chip(label: Text('⏱ ${_tempo(_th)}')),
        Chip(label: Text('s = ${fmt(sNow)} m')),
        Chip(label: Text('ND = ${fmt(nd)} m')),
        Chip(label: Text(_rotulo)),
      ]),
      const SizedBox(height: 8),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AspectRatio(
            aspectRatio: 420 / 170,
            child: CustomPaint(
              painter: ChartPainter(
                tp: _tp,
                tau: _tau,
                sf: _sf,
                hist: List<Offset>.of(_hist),
                th: _th,
                s: _s,
                tStop: _tStop,
                ativo: ativo,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
          'Curva tracejada = rebaixamento esperado para a vazão simulada (aproximação exponencial ilustrativa, constante de tempo = ¼ do tempo de bombeamento). Não substitui a interpretação do teste (Theis / Cooper-Jacob).',
          style: TextStyle(color: muted, fontSize: 11.5, height: 1.4)),
      const SizedBox(height: 18),
      PrimaryButton('Baixar relatório em PDF', _pdf),
    ]);
  }

  Future<void> _pdf() async {
    final msg = ScaffoldMessenger.of(context);
    try {
      await gerarRelatorioPdf(
        poco: _p,
        a: widget.analysis,
        q: _q,
        tp: _tp,
        sf: _sf,
        hist: List<Offset>.of(_hist),
        th: _th,
        s: _s,
        tStop: _tStop,
      );
    } catch (e) {
      msg.showSnackBar(
          SnackBar(content: Text('Não foi possível gerar o PDF: $e')));
    }
  }

  Widget _leg(Color c, String t) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: c, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(t, style: const TextStyle(fontSize: 11.5)),
      ]);
}
