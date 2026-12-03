// lib/domain/municipios.dart
// Lê os contornos (GeoJSON) e os nomes dos municípios do Maranhão (IBGE),
// guardados em assets/. Não usa internet.
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

/// Um pedaço de município (anel externo + buracos). Municípios com ilhas
/// podem ter mais de um pedaço.
class MunPart {
  MunPart(this.anel, this.buracos) {
    var a = 90.0, b = -90.0, c = 180.0, d = -180.0;
    for (final p in anel) {
      if (p.latitude < a) a = p.latitude;
      if (p.latitude > b) b = p.latitude;
      if (p.longitude < c) c = p.longitude;
      if (p.longitude > d) d = p.longitude;
    }
    minLat = a;
    maxLat = b;
    minLon = c;
    maxLon = d;
  }
  final List<LatLng> anel;
  final List<List<LatLng>> buracos;
  late final double minLat, maxLat, minLon, maxLon;

  bool contem(LatLng p) {
    if (p.latitude < minLat ||
        p.latitude > maxLat ||
        p.longitude < minLon ||
        p.longitude > maxLon) {
      return false;
    }
    if (!_dentro(anel, p)) return false;
    for (final h in buracos) {
      if (_dentro(h, p)) return false;
    }
    return true;
  }

  /// Teste do raio (ponto dentro do polígono).
  static bool _dentro(List<LatLng> r, LatLng p) {
    var dentro = false;
    for (var i = 0, j = r.length - 1; i < r.length; j = i++) {
      final yi = r[i].latitude, xi = r[i].longitude;
      final yj = r[j].latitude, xj = r[j].longitude;
      final cruza = ((yi > p.latitude) != (yj > p.latitude)) &&
          (p.longitude < (xj - xi) * (p.latitude - yi) / (yj - yi) + xi);
      if (cruza) dentro = !dentro;
    }
    return dentro;
  }

  double get area {
    var s = 0.0;
    for (var i = 0; i < anel.length; i++) {
      final a = anel[i], b = anel[(i + 1) % anel.length];
      s += a.longitude * b.latitude - b.longitude * a.latitude;
    }
    return s.abs() / 2;
  }

  /// Centro (centróide) do anel, para colocar o nome.
  LatLng get centro {
    var a = 0.0, cx = 0.0, cy = 0.0;
    for (var i = 0; i < anel.length; i++) {
      final p = anel[i], q = anel[(i + 1) % anel.length];
      final cr = p.longitude * q.latitude - q.longitude * p.latitude;
      a += cr;
      cx += (p.longitude + q.longitude) * cr;
      cy += (p.latitude + q.latitude) * cr;
    }
    if (a.abs() < 1e-12) {
      return LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2);
    }
    final c = LatLng(cy / (3 * a), cx / (3 * a));
    return _dentro(anel, c)
        ? c
        : LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2);
  }
}

class Municipio {
  Municipio(this.codigo, this.nome, this.partes) {
    var maior = partes.first;
    for (final x in partes) {
      if (x.area > maior.area) maior = x;
    }
    centro = maior.centro;
  }
  final String codigo; // código IBGE (7 dígitos)
  final String nome;
  final List<MunPart> partes;
  late final LatLng centro;

  bool contem(LatLng p) => partes.any((x) => x.contem(p));
}

class MunicipiosRepo {
  static List<Municipio>? _cache;

  /// Carrega uma vez só e guarda na memória.
  static Future<List<Municipio>> carregar() async {
    final c = _cache;
    if (c != null) return c;

    final geo =
        jsonDecode(await rootBundle.loadString('assets/municipios_ma.geojson'))
            as Map<String, dynamic>;
    final nomesJson = jsonDecode(
            await rootBundle.loadString('assets/municipios_ma_nomes.json'))
        as List<dynamic>;
    final nomes = <String, String>{
      for (final x in nomesJson) '${x['id']}': x['nome'] as String,
    };

    List<LatLng> anel(dynamic r) => [
          for (final c in r as List<dynamic>)
            LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
        ];

    final out = <Municipio>[];
    for (final f in geo['features'] as List<dynamic>) {
      final cod = '${f['properties']['codarea']}';
      final g = f['geometry'] as Map<String, dynamic>;
      final coords = g['coordinates'] as List<dynamic>;
      // Polygon = lista de anéis; MultiPolygon = lista de polígonos
      final polis = g['type'] == 'MultiPolygon' ? coords : [coords];
      final partes = <MunPart>[];
      for (final poli in polis) {
        final aneis = poli as List<dynamic>;
        partes.add(MunPart(
            anel(aneis.first), [for (final h in aneis.skip(1)) anel(h)]));
      }
      if (partes.isEmpty) continue;
      out.add(Municipio(cod, nomes[cod] ?? 'Município $cod', partes));
    }
    _cache = out;
    return out;
  }

  /// Município que contém o ponto (ou null).
  static Municipio? em(List<Municipio> lista, LatLng p) {
    for (final m in lista) {
      if (m.contem(p)) return m;
    }
    return null;
  }
}
