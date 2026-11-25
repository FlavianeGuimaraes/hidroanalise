import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/coordenadas.dart';

class _Item {
  const _Item(this.titulo, this.valor, this.explicacao);
  final String titulo, valor, explicacao;
}

/// Conversor de coordenadas com explicação de cada formato.
class CoordinatePage extends StatefulWidget {
  const CoordinatePage({super.key});
  @override
  State<CoordinatePage> createState() => _CoordinatePageState();
}

class _CoordinatePageState extends State<CoordinatePage> {
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  String? _erro;
  List<_Item> _res = [];

  @override
  void dispose() {
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  void _exemplo() {
    _lat.text = '3° 32\' 55" S';
    _lon.text = '44° 54\' 26" O';
    _calcular();
  }

  String _meridiano(int g) => '${g.abs()}°${g < 0 ? 'O' : 'L'}';

  void _calcular() {
    FocusScope.of(context).unfocus();
    final la = parseCoordinate(_lat.text, isLat: true);
    final lo = parseCoordinate(_lon.text, isLat: false);
    if (la == null || lo == null) {
      setState(() {
        _erro =
            'Não consegui entender a coordenada. Exemplos: -3.548913  ou  3° 32\' 55" S';
        _res = [];
      });
      return;
    }
    if (la < -80 || la > 84) {
      setState(() {
        _erro = 'UTM e MGRS só existem entre 80°S e 84°N.';
        _res = [];
      });
      return;
    }
    final u = toUtm(la, lo);
    final ini = (u.zone - 1) * 6 - 180;
    final mgrs = toMgrs(la, lo);
    final p = mgrs.split(' ');
    setState(() {
      _erro = null;
      _res = [
        _Item(
            'Graus decimais',
            '${la.toStringAsFixed(6)}, ${lo.toStringAsFixed(6)}',
            'Cada eixo é um único número. Latitude: positivo = Norte, negativo = Sul. '
                'Longitude: negativo = Oeste (todo o Brasil tem longitude negativa). '
                'É o formato do GPS do celular e do Google Maps.'),
        _Item(
            'Graus, minutos e segundos',
            '${toDms(la)}\n${toDms(lo, isLat: false)}',
            '1 grau = 60 minutos (′) e 1 minuto = 60 segundos (″). '
                'Os graus inteiros ficam como estão; a parte decimal × 60 vira minutos; '
                'a parte decimal dos minutos × 60 vira segundos. '
                'S = Sul e O = Oeste.'),
        _Item(
            'Graus e minutos decimais',
            '${toDm(la)}\n${toDm(lo, isLat: false)}',
            'Meio-termo: graus inteiros e minutos com casas decimais, sem segundos. '
                'Aparece em GPS de mão e cartas náuticas.'),
        _Item(
            'UTM (WGS84)',
            'Zona ${u.zone}${u.band} · ${u.hemisphere}\n'
                'E ${u.easting.toStringAsFixed(2)} m\n'
                'N ${u.northing.toStringAsFixed(2)} m',
            'O mundo é dividido em 60 zonas de 6° de longitude. '
                'Sua zona ${u.zone} vai de ${_meridiano(ini)} a ${_meridiano(ini + 6)} '
                '(meridiano central ${_meridiano(ini + 3)}); a letra ${u.band} é a faixa de latitude.\n'
                'E (leste): metros a partir de uma linha 500.000 m a oeste do meridiano central. '
                'Acima de 500.000 = leste do meridiano central; abaixo = oeste.\n'
                'N (norte): metros contados a partir do Equador'
                '${u.south ? '; no hemisfério Sul soma-se 10.000.000 m para não haver número negativo' : ''}.\n'
                'É o formato usado em mapas, topografia e SIG, e já vem em metros.'),
        _Item(
            'MGRS',
            mgrs,
            'É o UTM escrito em forma compacta, com precisão de 1 m.\n'
                '${p[0]} = zona e faixa de latitude.\n'
                '${p[1]} = quadrado de 100 km × 100 km dentro da zona.\n'
                '${p[2]} = metros a leste dentro do quadrado.\n'
                '${p[3]} = metros ao norte dentro do quadrado.\n'
                'Usado em sistemas militares e de resgate.'),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Conversor de coordenadas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.info_outline, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    const Text('Como usar',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  const Text(
                      'Digite a latitude e a longitude em qualquer formato e toque em Calcular. '
                      'Você pode usar:\n'
                      '• decimal: -3.548913 (vírgula também vale)\n'
                      '• graus, min e seg: 3° 32\' 55" S  ou  3 32 55 S\n'
                      '• graus e min decimais: 3 32.9 S\n\n'
                      'Sul e Oeste podem ser escritos com S e O (ou W), ou com o sinal de menos. '
                      'No Brasil a longitude é sempre negativa (Oeste).',
                      style: TextStyle(fontSize: 13, height: 1.4)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _lat,
            decoration: const InputDecoration(
                labelText: 'Latitude',
                hintText: '-3.548913  ou  3° 32\' 55" S',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _lon,
            decoration: const InputDecoration(
                labelText: 'Longitude',
                hintText: '-44.907288  ou  44° 54\' 26" O',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: _calcular,
              icon: const Icon(Icons.calculate),
              label: const Text('Calcular')),
          TextButton(onPressed: _exemplo, child: const Text('Usar um exemplo')),
          if (_erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_erro!, style: TextStyle(color: cs.error)),
            ),
          const SizedBox(height: 8),
          for (final it in _res)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(it.titulo,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15))),
                      IconButton(
                        tooltip: 'Copiar',
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: it.valor));
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Copiado')));
                        },
                      ),
                    ]),
                    SelectableText(it.valor,
                        style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: cs.primary)),
                    const SizedBox(height: 8),
                    Text(it.explicacao,
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: cs.onSurface.withOpacity(0.7))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
