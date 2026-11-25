// lib/domain/poco.dart
import 'camadas.dart';

class Poco {
  Poco([Map<String, dynamic>? d])
      : data = d ??
            {'use': 'Irrigação', 'testType': 'Rebaixamento', 'pumpTime': 24.0};

  final Map<String, dynamic> data;

  /// Cópia profunda: as camadas também são copiadas, para que editar o
  /// rascunho não altere o poço original antes de salvar.
  Poco copy() {
    final m = Map<String, dynamic>.from(data);
    if (m['layers'] is List) {
      m['layers'] = (m['layers'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    return Poco(m);
  }

  double? n(String k) => (data[k] as num?)?.toDouble();
  String s(String k) => (data[k] as String?) ?? '';

  String get name => s('name');
  String get location => s('location');
  String get use => s('use');
  String get testType => s('testType');
  double? get depth => n('depth');
  double? get pumpHeight => n('pumpHeight');
  double? get ne => n('ne');
  double? get nd => n('nd');
  double? get testFlow => n('testFlow');
  double? get reqFlow => n('reqFlow');
  double? get hoursDay => n('hoursDay');
  double? get lat => n('lat');
  double? get lon => n('lon');

  /// Camadas litológicas (vazio = perfil ilustrativo).
  List<Camada> get layers => ((data['layers'] as List?) ?? const [])
      .map((e) => Camada.fromMap(Map<String, dynamic>.from(e as Map)))
      .toList();
  set layers(List<Camada> v) =>
      data['layers'] = v.map((c) => c.toMap()).toList();

  /// Campos mínimos para calcular.
  bool get hasData =>
      [depth, ne, nd, testFlow, reqFlow, hoursDay].every((v) => v != null);
}
