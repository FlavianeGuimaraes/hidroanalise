import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../domain/hydro_calc.dart';
import '../../domain/municipios.dart';
import '../../domain/poco.dart';
import '../../state/app_state.dart';
import 'form_screen.dart';

bool _hasCoords(Poco p) =>
    p.lat != null && p.lon != null && p.lat!.abs() <= 90 && p.lon!.abs() <= 180;

/// Converte graus decimais em graus, minutos e segundos (ex.: 8° 10′ 37,2″ S).
String grausMinSeg(double v, {required bool lat}) {
  final h = lat ? (v >= 0 ? 'N' : 'S') : (v >= 0 ? 'L' : 'O');
  final total = (v.abs() * 36000).round(); // décimos de segundo
  final g = total ~/ 36000;
  final m = (total % 36000) ~/ 600;
  final s = (total % 600) / 10;
  return '$g° $m′ ${s.toStringAsFixed(1).replaceAll('.', ',')}″ $h';
}

String _gms(Poco p) =>
    '${grausMinSeg(p.lat!, lat: true)}, ${grausMinSeg(p.lon!, lat: false)}';

/// Análise de sustentabilidade do poço (null = sem dados suficientes).
Analysis? _analise(Poco p) {
  if (!p.hasData) return null;
  return analyze(
      depth: p.depth!,
      ne: p.ne!,
      nd: p.nd!,
      testFlow: p.testFlow!,
      reqFlow: p.reqFlow!,
      hoursDay: p.hoursDay!);
}

/// Verde = sustentável, vermelho = não sustentável, cinza = sem dados.
Color _cor(Analysis? a) => a == null
    ? Colors.grey
    : (a.sustainable ? Colors.green.shade600 : AppColors.danger);

enum _Base { escuro, claro, satelite }

// =====================================================================
// ABA "MAPA": o mapa abre SEMPRE, mesmo sem poços salvos
// =====================================================================
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});
  @override
  Widget build(BuildContext context) => const WellMapPage(embedded: true);
}

class WellMapPage extends StatefulWidget {
  const WellMapPage({super.key, this.focus, this.embedded = false});
  final Poco? focus;

  /// true = dentro da aba (sem seta de voltar).
  final bool embedded;
  @override
  State<WellMapPage> createState() => _WellMapPageState();
}

class _WellMapPageState extends State<WellMapPage> {
  final _ctrl = MapController();
  _Base? _base; // null = segue o tema do app

  // ---- camada de municípios (IBGE) ----
  List<Municipio>? _muns;
  bool _mostrarMun = false, _mostrarNomes = true, _carregando = false;
  Municipio? _sel;
  double _zoomAtual = 6;
  LatLngBounds? _vis;
  List<Polygon>? _polys;
  String _polysKey = '';

  Future<void> _ligarMun(bool v) async {
    if (v && _muns == null) {
      setState(() => _carregando = true);
      try {
        _muns = await MunicipiosRepo.carregar();
      } catch (e) {
        if (!mounted) return;
        setState(() => _carregando = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Não foi possível carregar os municípios: $e')));
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _carregando = false;
      _mostrarMun = v;
      if (!v) _sel = null;
    });
  }

  void _tocouNoMapa(LatLng p) {
    if (!_mostrarMun || _muns == null) return;
    final m = MunicipiosRepo.em(_muns!, p);
    setState(() => _sel = (m == null || m == _sel) ? null : m);
  }

  void _camadas() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const ListTile(
                  title: Text('Camadas do mapa',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              SwitchListTile(
                title: const Text('Municípios'),
                subtitle: Text(_carregando
                    ? 'Carregando contornos…'
                    : 'Contornos do IBGE (Maranhão)'),
                value: _mostrarMun,
                onChanged: (v) async {
                  await _ligarMun(v);
                  setSt(() {});
                },
              ),
              SwitchListTile(
                title: const Text('Nomes dos municípios'),
                subtitle: const Text('Aparecem ao aproximar o mapa'),
                value: _mostrarNomes,
                onChanged: _mostrarMun
                    ? (v) {
                        setState(() => _mostrarNomes = v);
                        setSt(() {});
                      }
                    : null,
              ),
              const SwitchListTile(
                  title: Text('Bacias hidrográficas'),
                  subtitle: Text('Em breve'),
                  value: false,
                  onChanged: null),
              const SwitchListTile(
                  title: Text('Sistemas aquíferos'),
                  subtitle: Text('Em breve'),
                  value: false,
                  onChanged: null),
            ]),
          ),
        ),
      ),
    );
  }

  /// Polígonos (guardados em memória; só refaz se mudar fundo ou seleção).
  List<Polygon> _poligonos(Color cor, String chave) {
    if (_polys != null && _polysKey == chave) return _polys!;
    final lista = <Polygon>[];
    for (final m in _muns!) {
      final sel = m == _sel;
      for (final x in m.partes) {
        lista.add(Polygon(
          points: x.anel,
          holePointsList: x.buracos.isEmpty ? null : x.buracos,
          borderColor: sel ? cor : cor.withOpacity(.55),
          borderStrokeWidth: sel ? 2.4 : 1.0,
          color: sel ? cor.withOpacity(.22) : null,
        ));
      }
    }
    _polysKey = chave;
    return _polys = lista;
  }

  void _fitAll(List<Poco> pts) {
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _ctrl.move(LatLng(pts.first.lat!, pts.first.lon!), 14);
      return;
    }
    final bounds =
        LatLngBounds.fromPoints([for (final p in pts) LatLng(p.lat!, p.lon!)]);
    _ctrl.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(70)));
  }

  void _zoom(double d) {
    final cam = _ctrl.camera;
    _ctrl.move(cam.center, (cam.zoom + d).clamp(2.0, 19.0));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _linha(String r, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(r, style: const TextStyle(fontSize: 13)),
          Text(v,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ]),
      );

  void _detalhes(Poco p) {
    final a = _analise(p);
    final cor = _cor(a);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name.isEmpty ? 'Poço' : p.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              // coordenadas em graus, minutos e segundos
              Text(_gms(p), style: const TextStyle(fontSize: 12.5)),
              Text('${fmt(p.lat, 5)}, ${fmt(p.lon, 5)}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: cor.withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cor)),
                child: Text(
                    a == null
                        ? 'SEM DADOS DE TESTE'
                        : (a.sustainable ? 'SUSTENTÁVEL' : 'NÃO SUSTENTÁVEL'),
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: cor)),
              ),
              const SizedBox(height: 12),
              if (a == null)
                const Text(
                    'Preencha NE, ND, vazões e horas do poço para ver a análise.',
                    style: TextStyle(fontSize: 13))
              else ...[
                _linha('Nível estático (NE)', '${fmt(p.ne)} m'),
                _linha('Nível dinâmico (ND)', '${fmt(p.nd)} m'),
                _linha('Rebaixamento (s)', '${fmt(p.nd! - p.ne!)} m'),
                _linha('Vazão de teste', '${fmt(p.testFlow, 2)} m³/h'),
                _linha('Vazão requerida', '${fmt(p.reqFlow, 2)} m³/h'),
                _linha('Vazão máx. sustentável', '${fmt(a.vm, 1)} m³/h'),
              ],
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Abrir poço'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => FormScreen(original: p)));
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copiar coord.'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                          text:
                              '${_gms(p)}\n(${fmt(p.lat, 6)}, ${fmt(p.lon, 6)})'));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Coordenadas copiadas')));
                    },
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  /// Lista de todos os poços (com e sem coordenadas).
  void _lista(List<Poco> todos) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .6,
        maxChildSize: .9,
        builder: (_, sc) => todos.isEmpty
            ? const Center(child: Text('Nenhum poço salvo ainda.'))
            : ListView.builder(
                controller: sc,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: todos.length,
                itemBuilder: (_, i) {
                  final p = todos[i];
                  final has = _hasCoords(p);
                  return ListTile(
                    leading: Icon(Icons.circle,
                        size: 16, color: has ? _cor(_analise(p)) : Colors.grey),
                    title: Text(p.name.isEmpty ? 'Poço ${i + 1}' : p.name),
                    subtitle: Text(has
                        ? _gms(p)
                        : 'Sem coordenadas — edite o poço para adicionar.'),
                    trailing: has ? const Icon(Icons.chevron_right) : null,
                    onTap: has
                        ? () {
                            Navigator.pop(ctx);
                            _ctrl.move(LatLng(p.lat!, p.lon!), 15);
                            _detalhes(p);
                          }
                        : null,
                  );
                },
              ),
      ),
    );
  }

  Widget _legendaItem(Color c, String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Text(t, style: const TextStyle(fontSize: 11.5)),
        ]),
      );

  Widget _marcador(Poco p, bool destaque, Palette palette) {
    final c = _cor(_analise(p));
    return GestureDetector(
      onTap: () => _detalhes(p),
      child: Column(children: [
        Container(
          height: 20,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: palette.card.withOpacity(.92),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: destaque ? c : Colors.transparent)),
          child: Text(p.name.isEmpty ? 'Poço' : p.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: destaque ? FontWeight.bold : FontWeight.w500)),
        ),
        const SizedBox(height: 4),
        Container(
          width: destaque ? 22 : 18,
          height: destaque ? 22 : 18,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: c.withOpacity(.7), blurRadius: 12)],
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todos = context.watch<AppState>().projects;
    final pts = todos.where(_hasCoords).toList();
    final focus = widget.focus;
    final palette = Palette.of(context);
    final start = focus ?? (pts.isNotEmpty ? pts.first : null);
    final base = _base ??
        (Theme.of(context).brightness == Brightness.dark
            ? _Base.escuro
            : _Base.claro);

    // Esri não exige chave de API (o CARTO passou a exigir).
    const esri = 'https://server.arcgisonline.com/ArcGIS/rest/services';
    final url = switch (base) {
      _Base.escuro =>
        '$esri/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}',
      _Base.claro =>
        '$esri/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
      _Base.satelite => '$esri/World_Imagery/MapServer/tile/{z}/{y}/{x}',
    };
    // camada só com nomes de cidades, rios e rodovias (por cima do fundo cinza)
    final rotulos = switch (base) {
      _Base.escuro =>
        '$esri/Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
      _Base.claro =>
        '$esri/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
      _Base.satelite => null,
    };

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: Text(focus == null
            ? 'Mapa de poços (${todos.length})'
            : (focus.name.isEmpty ? 'Poço' : focus.name)),
        actions: [
          IconButton(
            tooltip: 'Lista de poços',
            icon: const Icon(Icons.format_list_bulleted),
            onPressed: () => _lista(todos),
          ),
          IconButton(
            tooltip: 'Ver todos os poços',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: () => _fitAll(pts),
          ),
        ],
      ),
      body: Stack(children: [
        FlutterMap(
          mapController: _ctrl,
          options: MapOptions(
            // sem poços: abre no Maranhão
            initialCenter: start == null
                ? const LatLng(-5.2, -45.3)
                : LatLng(start.lat!, start.lon!),
            initialZoom: start == null ? 6 : (focus != null ? 15 : 12),
            onMapReady: () {
              if (focus == null) _fitAll(pts);
            },
            onTap: (_, p) => _tocouNoMapa(p),
            onPositionChanged: (cam, _) {
              final z = cam.zoom;
              final b = cam.visibleBounds;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                if (_mostrarMun && _mostrarNomes) {
                  setState(() {
                    _zoomAtual = z;
                    _vis = b;
                  });
                } else {
                  _zoomAtual = z;
                  _vis = b;
                }
              });
            },
          ),
          children: [
            TileLayer(
              urlTemplate: url,
              maxNativeZoom: base == _Base.satelite ? 19 : 16,
              maxZoom: 19,
              userAgentPackageName: 'com.example.hidroanalise',
            ),
            if (rotulos != null)
              TileLayer(
                urlTemplate: rotulos,
                maxNativeZoom: 16,
                maxZoom: 19,
                userAgentPackageName: 'com.example.hidroanalise',
              ),
            if (_mostrarMun && _muns != null)
              PolygonLayer(
                  polygons: _poligonos(
                      base == _Base.claro
                          ? const Color(0xFF1E66D0)
                          : const Color(0xFF22D3EE),
                      '${base.name}|${_sel?.codigo}')),
            if (_mostrarMun && _mostrarNomes && _muns != null)
              MarkerLayer(markers: [
                for (final m in _muns!)
                  if (m == _sel ||
                      (_zoomAtual >= 8.5 &&
                          (_vis == null || _vis!.contains(m.centro))))
                    Marker(
                      point: m.centro,
                      width: 140,
                      height: 20,
                      child: IgnorePointer(
                        child: Center(
                          child: Text(m.nome,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: base == _Base.claro
                                      ? const Color(0xFF12304f)
                                      : Colors.white,
                                  shadows: [
                                    Shadow(
                                        blurRadius: 3,
                                        color: base == _Base.claro
                                            ? Colors.white
                                            : Colors.black),
                                    Shadow(
                                        blurRadius: 6,
                                        color: base == _Base.claro
                                            ? Colors.white
                                            : Colors.black),
                                  ])),
                        ),
                      ),
                    ),
              ]),
            MarkerLayer(markers: [
              for (final p in pts)
                Marker(
                  point: LatLng(p.lat!, p.lon!),
                  width: 100,
                  height: 66,
                  child: _marcador(p, p == focus, palette),
                ),
            ]),
            RichAttributionWidget(attributions: [
              TextSourceAttribution(base == _Base.satelite
                  ? 'Esri World Imagery'
                  : 'Esri, HERE, Garmin, © OpenStreetMap contributors'),
            ]),
          ],
        ),
        // Seletor de fundo do mapa
        Positioned(
          top: 10,
          left: 12,
          child: SegmentedButton<_Base>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: _Base.escuro, label: Text('Escuro')),
              ButtonSegment(value: _Base.claro, label: Text('Claro')),
              ButtonSegment(value: _Base.satelite, label: Text('Satélite')),
            ],
            selected: {base},
            onSelectionChanged: (s) => setState(() => _base = s.first),
          ),
        ),
        // Botão de camadas
        Positioned(
          top: 10,
          right: 12,
          child: Material(
            color: palette.card.withOpacity(.92),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _camadas,
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: _carregando
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Icon(Icons.layers_outlined, size: 22),
              ),
            ),
          ),
        ),
        // Município selecionado
        if (_sel != null)
          Positioned(
            top: 56,
            left: 12,
            right: 12,
            child: Card(
              color: palette.card.withOpacity(.96),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_sel!.nome,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                          Builder(builder: (_) {
                            final n = pts
                                .where(
                                    (p) => _sel!.contem(LatLng(p.lat!, p.lon!)))
                                .length;
                            return Text(
                                'Maranhão · $n poço${n == 1 ? '' : 's'} cadastrado${n == 1 ? '' : 's'}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey));
                          }),
                        ]),
                  ),
                  IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => setState(() => _sel = null)),
                ]),
              ),
            ),
          ),
        // Aviso quando ainda não há poços com coordenadas
        if (pts.isEmpty && _sel == null)
          Positioned(
            top: 58,
            left: 12,
            right: 12,
            child: Card(
              color: palette.card.withOpacity(.95),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(children: [
                  Icon(Icons.info_outline, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Nenhum poço com coordenadas ainda. Salve um poço com latitude e longitude e ele aparece aqui.',
                          style: TextStyle(fontSize: 12.5))),
                ]),
              ),
            ),
          ),
        // Zoom
        Positioned(
          right: 12,
          bottom: 48,
          child: Column(children: [
            FloatingActionButton.small(
              heroTag: 'zoomIn',
              tooltip: 'Aproximar',
              onPressed: () => _zoom(1),
              child: const Icon(Icons.add),
            ),
            const SizedBox(height: 8),
            FloatingActionButton.small(
              heroTag: 'zoomOut',
              tooltip: 'Afastar',
              onPressed: () => _zoom(-1),
              child: const Icon(Icons.remove),
            ),
          ]),
        ),
        // Legenda
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
            decoration: BoxDecoration(
                color: palette.card.withOpacity(.9),
                borderRadius: BorderRadius.circular(12)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legendaItem(Colors.green.shade600, 'Sustentável'),
                _legendaItem(AppColors.danger, 'Não sustentável'),
                _legendaItem(Colors.grey, 'Sem dados'),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
