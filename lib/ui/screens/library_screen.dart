import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../widgets/common.dart';

class LibItem {
  const LibItem(this.title, this.summary,
      {this.steps = const [], this.formula, this.tip});
  final String title, summary;
  final List<String> steps;
  final String? formula, tip;
}

const library = <String, List<LibItem>>{
  'Conceitos para outorga': [
    LibItem('O que é a outorga de água subterrânea',
        'Autorização do órgão gestor de recursos hídricos para captar água de um poço. Ela define quanto (vazão), por quanto tempo (horas por dia) e para qual finalidade a água pode ser usada. Está prevista na Lei 9.433/1997 (Política Nacional de Recursos Hídricos).',
        steps: [
          'O órgão confere se o poço foi construído e testado corretamente.',
          'Compara a vazão pedida (VR) com o que o poço comprovou no teste.',
          'Verifica se a captação não prejudica poços vizinhos nem o aquífero.',
          'Emite a outorga com vazão, regime de bombeamento e prazo.',
        ],
        tip:
            'Usos isentos, prazos e documentos mudam de estado para estado. Confirme sempre a norma do órgão gestor da sua região.'),
    LibItem('Dados que o órgão analisa',
        'O processo técnico reúne os dados do poço e do teste de bombeamento. Quanto mais completos e coerentes, mais rápida a análise.',
        steps: [
          'Localização: coordenadas e município.',
          'Perfil construtivo e litológico: profundidade, diâmetros, revestimento e seção filtrante (crivo).',
          'Teste de bombeamento: vazão de teste, NE, ND, tempo de bombeamento e recuperação.',
          'Equipamento: profundidade de instalação da bomba.',
          'Pedido: vazão requerida, horas de bombeamento por dia e finalidade do uso.',
          'Qualidade da água, quando o órgão exigir.',
        ],
        tip:
            'Use o conversor de coordenadas da calculadora para deixar a localização no formato do formulário.'),
    LibItem('Nível estático (NE)',
        'Profundidade da água com o poço em repouso. Na outorga é o ponto de partida: mostra onde está o topo da água no aquífero e serve de base para o rebaixamento e para a coluna de água disponível.',
        steps: [
          'Desligue a bomba e aguarde a recuperação total (12 a 24 h).',
          'Desça a sonda de nível até o contato com a água.',
          'Anote a profundidade a partir da boca do revestimento.',
          'Repita em outro horário para confirmar a estabilização.',
        ],
        tip:
            'Meça sempre do mesmo ponto de referência e anote a data: o NE varia entre a seca e a chuva.'),
    LibItem('Nível dinâmico (ND) e rebaixamento (s)',
        'ND é a profundidade da água no fim do bombeamento, com o nível estabilizado. O rebaixamento (s) é quanto o nível desceu. O órgão usa esse valor para ver se o poço aguenta a vazão pedida sem esvaziar.',
        steps: [
          'Ligue a bomba com vazão constante e conhecida.',
          'Meça o nível em intervalos crescentes (1, 5, 10, 20, 30, 60 min…).',
          'Continue até o nível parar de cair.',
          'Registre o ND junto com a vazão do teste (VT).',
        ],
        formula: 's = ND − NE',
        tip:
            'NE 13,4 m e ND 18,81 m → s = 5,41 m. Nível que não estabiliza é sinal de alerta para a outorga.'),
    LibItem('Vazão de teste (VT) e vazão requerida (VR)',
        'VT é a vazão usada no teste. VR é a vazão que o usuário pede na outorga. A análise verifica se a VR cabe dentro do que o teste comprovou.',
        steps: [
          'Anote a VT medida no teste (m³/h).',
          'Defina a VR e as horas de bombeamento por dia.',
          'Calcule o volume: diário = VR × horas por dia.',
          'Compare VR e VT: pedir bem mais do que o teste comprovou costuma exigir justificativa técnica.',
        ],
        formula: 'Volume diário (m³) = VR (m³/h) × horas/dia',
        tip: '2 m³/h por 18 h → 36 m³/dia → 1.080 m³/mês.'),
    LibItem('Vazão específica (VE)',
        "Vazão obtida por metro de rebaixamento: mede a produtividade do poço. Com a VE dá para prever o nível dinâmico para a vazão pedida: ND' = VR / VE + NE.",
        formula: 'VE = VT / (ND − NE)',
        tip:
            'VT 2,49 m³/h e s 5,41 m → VE ≈ 0,46 m³/h/m. Quanto maior a VE, mais produtivo o poço.'),
    LibItem('Posição da bomba e seção filtrante (crivo)',
        "A bomba precisa ficar abaixo do nível dinâmico previsto, com folga, e o nível não deve descer abaixo do topo da seção filtrante. Por isso o órgão compara o ND' com a profundidade da bomba e do crivo.",
        steps: [
          "Calcule o ND' para a VR pedida: ND' = VR / VE + NE.",
          "Confira se a bomba está instalada abaixo do ND', com margem de segurança.",
          "Confira se o ND' fica acima do topo do crivo, para não expor o filtro ao ar.",
          'Se não ficar, reduza a VR ou aprofunde a bomba (quando o poço permitir).',
        ],
        tip:
            "A folga mínima entre o ND' e a bomba costuma ser definida pelo órgão ou pelo fabricante."),
    LibItem('Transmissividade (T)',
        'Mede a facilidade com que o aquífero transmite água em toda a sua espessura. É um dos parâmetros hidráulicos usados para avaliar a capacidade do aquífero e a interferência entre poços.',
        steps: [
          'Faça o teste de bombeamento com vazão constante (Q).',
          'Monte o gráfico de rebaixamento × tempo, com o tempo em escala logarítmica.',
          'Meça Δs: a queda do nível em um ciclo logarítmico (por exemplo, de 10 a 100 min).',
          'Aplique o método de Cooper-Jacob.',
        ],
        formula: 'T = 0,183 · Q / Δs',
        tip:
            'Use Q em m³/h e Δs em m para obter T em m²/h. A calculadora do app faz essa conta.'),
    LibItem('Interferência entre poços',
        'Quando um poço bombeia, o nível cai também ao redor dele. Se houver poços próximos, os cones de rebaixamento podem se sobrepor e reduzir a vazão dos vizinhos. O órgão avalia isso antes de outorgar.',
        steps: [
          'Localize os poços vizinhos (use o mapa do app).',
          'Observe a distância entre eles.',
          'Verifique se os vizinhos têm outorga ou uso registrado.',
          'Se houver risco, o órgão pode pedir monitoramento do poço vizinho ou reduzir a vazão.',
        ],
        tip:
            'Quanto maior a vazão, mais fundo o rebaixamento nos vizinhos; quanto mais tempo bombeando, mais longe ele chega.'),
    LibItem('Coordenadas e datum',
        'A localização do poço deve estar correta e no formato pedido pelo órgão (decimal, graus-minutos-segundos ou UTM). Erro de sinal ou de zona coloca o poço em outro lugar do mapa.',
        steps: [
          'Anote a coordenada do GPS no formato que o aparelho mostra.',
          'Converta para o formato exigido usando o conversor da calculadora.',
          'Confira no mapa do app se o ponto caiu no terreno certo.',
          'Informe no processo o datum usado (SIRGAS 2000 ou WGS84).',
        ],
        tip:
            'No Brasil a longitude é negativa (Oeste); com o sinal trocado o ponto vai parar no oceano. O conversor do app usa WGS84, que para esse uso é praticamente igual ao SIRGAS 2000.'),
  ],
  'Volumes de água': [
    LibItem('Volume diário, mensal e anual',
        'Projeta o consumo a partir da vazão requerida e das horas de bombeamento.',
        steps: [
          'Defina a vazão requerida (VR) em m³/h.',
          'Defina as horas de operação por dia.',
          'Diário = VR × horas; mensal = diário × 30; anual = diário × 365.',
        ],
        formula: 'Diário = VR × horas/dia',
        tip: '2 m³/h por 18 h → 36 m³/dia → 1.080 m³/mês → 13.140 m³/ano.'),
  ],
  'Tipos de teste de bombeamento': [
    LibItem('Teste de rebaixamento',
        'Bombeamento numa vazão fixa para medir quanto o nível cai até estabilizar.',
        steps: [
          'Escolha uma vazão de bombeamento fixa.',
          'Meça o nível em intervalos crescentes de tempo.',
          'Continue até estabilizar (ND), tipicamente 4 a 24 h.',
        ],
        tip: 'É o teste mais pedido para outorga de uso da água.'),
    LibItem('Teste de recuperação',
        'Depois de desligar a bomba, mede como o nível volta ao NE.',
        steps: [
          'Desligue a bomba ao final do teste de rebaixamento (t = 0).',
          'Meça o nível em intervalos regulares (1, 2, 5, 10, 20, 30, 60 min…).',
          'Continue até o nível se aproximar do NE original.',
        ],
        tip:
            'Se não recuperar perto do NE, pode haver superexplotação ou interferência.'),
    LibItem('Poço jorrante',
        'Poço em que a água sobe acima do terreno por pressão própria (artesiano).',
        steps: [
          'Meça a vazão de jorro natural na boca do poço.',
          'Meça a pressão com manômetro, se possível.',
          'Registre a vazão em intervalos para ver se cai com o tempo.',
        ],
        tip:
            'Mesmo jorrando, controle a vazão para não esgotar a pressão do aquífero.'),
  ],
  'Sustentabilidade do poço': [
    LibItem('Como calcular, passo a passo',
        'Avalia se a vazão requerida (VR) pode ser captada sem esgotar a coluna de água.',
        steps: [
          'VE = VT / (ND − NE).',
          "ND' = (VR / VE) + NE.",
          'CA = P − NE.',
          "PA = (P − ND') / CA × 100.",
          'VM = [P − (CA × 0,3) − NE] × VE, com 30% de margem de segurança.',
          'Se VR ≤ VM, o poço é SUSTENTÁVEL para essa vazão.',
        ],
        tip:
            'A margem de 30% evita expor a bomba; ajuste conforme a norma local.'),
  ],
};

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final e in library.entries) ...[
          SectionLabel(e.key),
          for (final it in e.value)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                shape: const Border(),
                title: Text(it.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.cyan)),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(it.summary,
                      style: TextStyle(
                          color: p.muted, fontSize: 12.5, height: 1.5)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < it.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${i + 1}. ${it.steps[i]}',
                          style: const TextStyle(fontSize: 12.5, height: 1.5)),
                    ),
                  if (it.formula != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 4, bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: AppColors.cyan.withOpacity(.08),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(it.formula!,
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: AppColors.cyan)),
                    ),
                  if (it.tip != null)
                    Text('💡 ${it.tip}',
                        style: const TextStyle(fontSize: 12, height: 1.5)),
                ],
              ),
            ),
        ],
      ]),
    );
  }
}
