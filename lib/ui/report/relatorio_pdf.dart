// lib/ui/report/relatorio_pdf.dart
// Relatório em PDF: dados, resultados, perfil litológico, camadas e gráfico.
// Cada bloco fica inteiro na página (não é cortado).
//
// Precisa dos pacotes:  flutter pub add pdf printing
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/format.dart';
import '../../domain/camadas.dart';
import '../../domain/hydro_calc.dart';
import '../../domain/poco.dart';
import '../widgets/profile_and_simulation.dart';

Future<Uint8List> _png(CustomPainter p, Size size, {double scale = 2.5}) async {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  canvas.scale(scale, scale);
  p.paint(canvas, size);
  final img = await rec
      .endRecording()
      .toImage((size.width * scale).round(), (size.height * scale).round());
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List();
}

Future<void> gerarRelatorioPdf({
  required Poco poco,
  required Analysis a,
  required double q, // vazão simulada
  required double tp, // tempo de bombeamento (h)
  required double sf, // rebaixamento no regime (m)
  required List<Offset> hist,
  required double th,
  required double s,
  required double tStop,
}) async {
  final depth = (poco.depth ?? 100) <= 0 ? 100.0 : poco.depth!;
  final ne = poco.ne ?? 0;
  final layers = camadasEfetivas(poco.layers, depth);

  final wellPng = await _png(
      WellPainter(
        layers: layers,
        depth: depth,
        ne: ne,
        nd: ne + sf,
        pumpH: poco.pumpHeight,
        crivo: poco.n('crivo'),
        pumping: false,
        recovering: false,
        clock: 0,
      ),
      const Size(420, 470));
  final chartPng = await _png(
      ChartPainter(
        tp: tp,
        tau: tp / 4,
        sf: sf,
        hist: hist,
        th: th,
        s: s,
        tStop: tStop,
        ativo: hist.length > 1,
      ),
      const Size(420, 170));

  String t(String v) => v.isEmpty ? '-' : v;
  String n(double? v, [int d = 2]) => v == null ? '-' : fmt(v, d);

  pw.Widget cell(List<String> r) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.RichText(
            text:
                pw.TextSpan(style: const pw.TextStyle(fontSize: 10), children: [
          pw.TextSpan(
              text: '${r[0]}: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TextSpan(text: r[1]),
        ])),
      );

  pw.Widget kv(List<List<String>> rows) => pw.Table(
        columnWidths: {
          0: const pw.FlexColumnWidth(1),
          1: const pw.FlexColumnWidth(1),
        },
        children: [
          for (var i = 0; i < rows.length; i += 2)
            pw.TableRow(children: [
              cell(rows[i]),
              i + 1 < rows.length ? cell(rows[i + 1]) : pw.SizedBox(),
            ]),
        ],
      );

  pw.Widget secao(String titulo, List<pw.Widget> filhos) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 14),
        child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(titulo,
                  style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900)),
              pw.Divider(color: PdfColors.grey400, thickness: .6),
              ...filhos,
            ]),
      );

  pw.Widget th0(String x) => pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(x,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)));
  pw.Widget td(String x) => pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(x, style: const pw.TextStyle(fontSize: 9)));

  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    build: (ctx) => [
      pw.Text('HidroAnalise - Relatorio de Teste de Bombeamento',
          style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Text('Gerado em ${DateTime.now().toString().substring(0, 16)}',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
      pw.SizedBox(height: 14),
      secao('Dados do poço - ${t(poco.name)}', [
        kv([
          ['Localização', t(poco.location)],
          ['Profundidade (P)', '${n(poco.depth, 1)} m'],
          ['Nível estático (NE)', '${n(poco.ne)} m'],
          ['Nível dinâmico (ND)', '${n(poco.nd)} m'],
          ['Vazão de teste (VT)', '${n(poco.testFlow, 1)} m³/h'],
          ['Vazão requerida (VR)', '${n(poco.reqFlow, 1)} m³/h'],
          ['Tipo de teste', t(poco.testType)],
          ['Finalidade', t(poco.use)],
        ]),
      ]),
      secao('Equipamento e crivo', [
        kv([
          ['Crivo', '${n(poco.n('crivo'), 1)} m'],
          ['Altura da bomba', '${n(poco.pumpHeight, 1)} m'],
          [
            'Motor',
            t([poco.s('motorMarca'), poco.s('motorModelo')]
                .where((e) => e.isNotEmpty)
                .join(' '))
          ],
          ['Bomba', t(poco.s('bombaModelo'))],
        ]),
      ]),
      secao('Resultados do cálculo', [
        kv([
          ['Rebaixamento (s)', '${fmt(a.s)} m'],
          ['Vazão específica (VE)', '${fmt(a.ve, 3)} m³/h/m'],
          ['Volume diário', '${fmt(a.volDaily, 1)} m³/dia'],
          ['Volume mensal', '${fmt(a.volMonth, 0)} m³'],
          ['Volume anual', '${fmt(a.volYear, 0)} m³'],
          ['Vazão máx. sustentável (VM)', '${fmt(a.vm, 1)} m³/h'],
          ['Coluna d\'água (CA)', '${fmt(a.ca, 1)} m'],
          ['Permanência d\'água (PA)', '${fmt(a.pa, 1)} %'],
          ['Vazão testada', a.sufficient ? 'SUFICIENTE' : 'INSUFICIENTE'],
          [
            'Sustentabilidade',
            a.sustainable ? 'SUSTENTÁVEL' : 'NÃO SUSTENTÁVEL'
          ],
        ]),
      ]),
      secao('Perfil litológico do poço', [
        pw.SizedBox(height: 6),
        pw.Center(child: pw.Image(pw.MemoryImage(wellPng), width: 360)),
      ]),
      secao('Camadas e legenda', [
        pw.SizedBox(height: 4),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey500, width: .5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(3),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(1),
          },
          children: [
            pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  th0('Camada'),
                  th0('Tipo'),
                  th0('De (m)'),
                  th0('Até (m)')
                ]),
            for (final l in layers)
              pw.TableRow(children: [
                td(l.nome.isEmpty ? l.tipo : l.nome),
                td(l.tipo),
                td(n(l.de, 1)),
                td(n(l.ate, 1)),
              ]),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Text(
            'Camadas conforme informado no formulário (sem camadas, o perfil é ilustrativo). O cone de rebaixamento segue um perfil logarítmico apenas para visualização; o raio de influência não é calculado.',
            style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
      ]),
      secao('Simulação do nível d\'água no tempo', [
        pw.SizedBox(height: 6),
        pw.Center(child: pw.Image(pw.MemoryImage(chartPng), width: 400)),
        pw.SizedBox(height: 6),
        pw.Text(
            'Vazão simulada: ${fmt(q, 1)} m³/h - rebaixamento no regime: ${fmt(sf)} m (ND ${fmt(ne + sf)} m) - tempo de bombeamento considerado: ${fmt(tp, 1)} h. '
            '${hist.length > 1 ? 'Linha contínua: simulação executada${tStop > 0 ? ' (bomba desligada em t = ${fmt(tStop, 1)} h, seguida da recuperação)' : ''}. ' : ''}'
            'Linha tracejada: curva esperada de rebaixamento. Aproximação exponencial ilustrativa; não substitui a interpretação do teste (Theis / Cooper-Jacob).',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800)),
      ]),
      pw.SizedBox(height: 10),
      pw.Text(
          'Relatório gerado pelo HidroAnalise. Não substitui laudo técnico assinado por profissional habilitado.',
          style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600)),
    ],
  ));

  final nome = ('relatorio-${poco.name.isEmpty ? 'poco' : poco.name}')
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-');
  await Printing.sharePdf(bytes: await doc.save(), filename: '$nome.pdf');
}
