// lib/domain/camadas.dart
// Camadas litológicas de um poço (editáveis, pois mudam de ponto a ponto).

const litTipos = [
  'Solo / aterro',
  'Areia',
  'Arenito',
  'Siltito',
  'Argila',
  'Saprolito (rocha alterada)',
  'Rocha fraturada / cristalina',
  'Calcário',
  'Cascalho / conglomerado',
  'Outro',
];

/// Sugestões de nome por tipo (o nome continua livre).
const litNomes = <String, List<String>>{
  'Solo / aterro': [
    'Solo superficial',
    'Solo argiloso',
    'Solo arenoso',
    'Solo laterítico',
    'Aterro',
    'Cobertura detrito-laterítica'
  ],
  'Areia': [
    'Areia fina',
    'Areia média',
    'Areia grossa',
    'Areia argilosa',
    'Areia siltosa',
    'Areia com cascalho'
  ],
  'Arenito': [
    'Arenito friável',
    'Arenito fino',
    'Arenito médio',
    'Arenito grosso',
    'Arenito argiloso',
    'Arenito silicificado',
    'Arenito fraturado'
  ],
  'Siltito': [
    'Siltito',
    'Siltito arenoso',
    'Siltito argiloso',
    'Siltito micáceo'
  ],
  'Argila': [
    'Argila plástica',
    'Argila arenosa',
    'Argila siltosa',
    'Argila variegada',
    'Argila mole',
    'Argila rija'
  ],
  'Saprolito (rocha alterada)': [
    'Saprolito',
    'Rocha muito alterada',
    'Rocha alterada',
    'Manto de intemperismo'
  ],
  'Rocha fraturada / cristalina': [
    'Granito',
    'Gnaisse',
    'Xisto',
    'Basalto',
    'Rocha sã',
    'Rocha fraturada',
    'Rocha cristalina'
  ],
  'Calcário': [
    'Calcário',
    'Calcário cárstico',
    'Calcário argiloso',
    'Dolomito',
    'Marga'
  ],
  'Cascalho / conglomerado': [
    'Cascalho',
    'Seixos',
    'Conglomerado',
    'Areia com seixos'
  ],
  'Outro': ['Folhelho', 'Laterita', 'Canga', 'Camada não identificada'],
};

const formacoes = [
  'Fm. Sambaíba',
  'Fm. Motuca',
  'Fm. Pedra de Fogo',
  'Fm. Corda',
  'Fm. Grajaú',
  'Fm. Itapecuru',
  'Fm. Cabeças',
  'Fm. Poti',
  'Fm. Piauí',
  'Fm. Serra Grande',
  'Fm. Barreiras',
  'Aluvião',
];

class Camada {
  Camada({this.tipo = 'Areia', this.nome = '', this.de, this.ate});

  String tipo;
  String nome;
  double? de;
  double? ate;

  Map<String, dynamic> toMap() =>
      {'tipo': tipo, 'nome': nome, 'de': de, 'ate': ate};

  factory Camada.fromMap(Map<String, dynamic> m) => Camada(
        tipo: (m['tipo'] as String?) ?? 'Areia',
        nome: (m['nome'] as String?) ?? '',
        de: (m['de'] as num?)?.toDouble(),
        ate: (m['ate'] as num?)?.toDouble(),
      );
}

/// Avisos sobre o preenchimento das camadas (lista vazia = tudo certo).
List<String> camadasAvisos(List<Camada> l, double? profundidade) {
  final out = <String>[];
  final v = l.where((c) => c.de != null && c.ate != null).toList()
    ..sort((a, b) => a.de!.compareTo(b.de!));
  for (final c in v) {
    if (c.ate! <= c.de!) {
      out.add(
          '"${c.nome.isEmpty ? c.tipo : c.nome}": "Até" deve ser maior que "De".');
    }
  }
  for (var i = 1; i < v.length; i++) {
    if (v[i].de! < v[i - 1].ate! - 0.001) {
      out.add(
          'Camadas se sobrepõem perto de ${v[i].de!.toStringAsFixed(1)} m.');
    } else if (v[i].de! > v[i - 1].ate! + 0.001) {
      out.add(
          'Há lacuna entre ${v[i - 1].ate!.toStringAsFixed(1)} e ${v[i].de!.toStringAsFixed(1)} m (aparece como "sem informação").');
    }
  }
  if (profundidade != null &&
      v.isNotEmpty &&
      v.last.ate! > profundidade + 0.001) {
    out.add(
        'Uma camada passa da profundidade do poço (${profundidade.toStringAsFixed(1)} m).');
  }
  return out;
}
