import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../domain/hydro_calc.dart';
import '../../domain/poco.dart';
import '../../state/app_state.dart';
import 'form_screen.dart';

bool _hasCoords(Poco p) =>
    p.lat != null && p.lon != null && p.lat!.abs() <= 90 && p.lon!.abs() <= 180;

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

/// Cor do marcador: verde = sustentável, vermelho = não sustentável, cinza = sem dados.
Color _cor(Analysis? a) => a == null
    ? Colors.grey
    : (a.sustainable ? Colors.green.shade600 : AppColors.danger);

// =====================================================================
// LISTA (aba "Mapa"): tocar num poço abre o mapa nele
// =====================================================================
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  void _aviso(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final list = context.watch<AppState>().projects;
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de poços (${list.length})'),
        actions: [
          IconButton(
            tooltip: 'Ver todos no mapa',
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              if (list.any(_hasCoords)) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WellMapPage()));
              } else {
                _aviso(context, 'Nenhum poço com coordenadas.');
              }
            },
          ),
        ],
      ),
      body: list.isEmpty
          ? const Center(child: Text('Nenhum poço salvo ainda.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final p = list[i];
                final has = _hasCoords(p);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(Icons.place,
                        color: has ? _cor(_analise(p)) : Colors.grey),
                    title: Text(p.name.isEmpty ? 'Poço ${i + 1}' : p.name),
                    subtitle: Text(has
                        ? '${fmt(p.lat, 5)}, ${fmt(p.lon, 5)}'
                        : 'Sem coordenadas — edite o poço para adicionar.'),
                    trailing: has ? const Icon(Icons.chevron_right) : null,
                    onTap: () {
                      if (has) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => WellMapPage(focus: p)));
                      } else {
                        _aviso(context, 'Este poço não tem coordenadas.');
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}

// =====================================================================
// MAPA: centralizado em um poço (focus) ou mostrando todos
// =====================================================================
class WellMapPage extends StatefulWidget {
  const WellMapPage({super.key, this.focus});
  final Poco? focus;
  @override
  State<WellMapPage> createState() => _WellMapPageState();
}

class _WellMapPageState extends State<WellMapPage> {
  final _ctrl = MapController();
  bool _satellite = false;

  void _fitAll(List<Poco> pts) {
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _ctrl.move(LatLng(pts.first.lat!, pts.first.lon!), 14);
      return;
    }
    final bounds =
        LatLngBounds.fromPoints([for (final p in pts) LatLng(p.lat!, p.lon!)]);
    _ctrl.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)));
  }

  void _zoom(double delta) {
    final cam = _ctrl.camera;
    _ctrl.move(cam.center, (cam.zoom + delta).clamp(2.0, 19.0));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _linha(String rotulo, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(rotulo, style: const TextStyle(fontSize: 13)),
            Text(valor,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  /// Cartão com os dados do poço, aberto ao tocar no marcador.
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
              Text('${fmt(p.lat, 5)}, ${fmt(p.lon, 5)}',
                  style: const TextStyle(fontSize: 12)),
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
                    label: const Text('Copiar coordenadas'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                          text: '${fmt(p.lat, 6)}, ${fmt(p.lon, 6)}'));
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

  Widget _legendaItem(Color c, String texto) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.location_on, color: c, size: 18),
          const SizedBox(width: 4),
          Text(texto, style: const TextStyle(fontSize: 11.5)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final pts = context.watch<AppState>().projects.where(_hasCoords).toList();
    final focus = widget.focus;
    final palette = Palette.of(context);
    final start = focus ?? (pts.isNotEmpty ? pts.first : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(focus == null
            ? 'Todos os poços'
            : (focus.name.isEmpty ? 'Poço' : focus.name)),
        actions: [
          if (focus != null)
            IconButton(
              tooltip: 'Centralizar neste poço',
              icon: const Icon(Icons.my_location),
              onPressed: () => _ctrl.move(LatLng(focus.lat!, focus.lon!), 15),
            ),
          IconButton(
            tooltip: 'Ver todos os poços',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: () => _fitAll(pts),
          ),
          IconButton(
            tooltip: 'Mapa / Satélite',
            icon: Icon(_satellite ? Icons.map_outlined : Icons.satellite_alt),
            onPressed: () => setState(() => _satellite = !_satellite),
          ),
        ],
      ),
      body: Stack(children: [
        FlutterMap(
          mapController: _ctrl,
          options: MapOptions(
            initialCenter: start == null
                ? const LatLng(-14.2, -51.9)
                : LatLng(start.lat!, start.lon!),
            initialZoom: start == null ? 4 : (focus != null ? 15 : 12),
            onMapReady: () {
              if (focus == null) _fitAll(pts);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: _satellite
                  ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                  : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.hidroanalise',
            ),
            MarkerLayer(markers: [
              for (final p in pts)
                Marker(
                  point: LatLng(p.lat!, p.lon!),
                  width: 90,
                  height: 64,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    // Tocar no marcador abre o cartão com os dados do poço.
                    onTap: () => _detalhes(p),
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(6),
                            border: p == focus
                                ? Border.all(color: _cor(_analise(p)), width: 2)
                                : null),
                        child: Text(p.name.isEmpty ? 'Poço' : p.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: p == focus
                                    ? FontWeight.bold
                                    : FontWeight.normal)),
                      ),
                      Icon(Icons.location_on,
                          color: _cor(_analise(p)), size: p == focus ? 42 : 34),
                    ]),
                  ),
                ),
            ]),
            RichAttributionWidget(attributions: [
              TextSourceAttribution(_satellite
                  ? 'Esri World Imagery'
                  : '© OpenStreetMap contributors'),
            ]),
          ],
        ),
        // Botões de zoom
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
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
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
        ),
      ]),
    );
  }
}
