// lib/ui/screens/library_screen.dart
// Biblioteca: Conceitos | Glossário | Normas.
// Precisa de:  flutter pub add url_launcher
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';

// ======================================================= dados
class LibItem {
  const LibItem(this.title, this.summary,
      {this.base,
      this.steps = const [],
      this.formula,
      this.vars = const [],
      this.example,
      this.warning,
      this.refs = const []});
  final String title, summary;
  final String? base, formula, example, warning;
  final List<String> steps, vars, refs;
  String? get tip => warning; // compatível com o código antigo
}

class GlossTerm {
  const GlossTerm(this.cat, this.term, this.def, this.related);
  final String cat, term, def;
  final List<String> related;
}

class NormaLink {
  const NormaLink(this.label, this.url);
  final String label, url;
}

class Norma {
  const Norma(
      this.tipo, this.orgao, this.titulo, this.desc, this.status, this.links,
      [this.nota]);
  final String tipo, orgao, titulo, desc, status;
  final List<NormaLink> links;
  final String? nota;
}

const library = <String, List<LibItem>>{
  "Conceitos para outorga": [
    LibItem("O que é a outorga de água subterrânea",
        "É a \"licença\" para usar a água do poço. O órgão gestor define quanto você pode retirar, por quantas horas por dia e para qual finalidade.",
        base:
            "A outorga de direito de uso é um dos instrumentos da Política Nacional de Recursos Hídricos (Lei 9.433/1997). Ela existe para controlar o quanto se retira de cada aquífero e garantir que a água seja compartilhada com outros usuários e com o meio ambiente. As águas subterrâneas são bens dos Estados (Constituição Federal, art. 26, I); por isso, em geral, quem concede a outorga é o órgão estadual de recursos hídricos.",
        steps: [
          "O órgão confere se o poço foi construído e testado corretamente.",
          "Compara a vazão pedida (VR) com o que o poço comprovou no teste.",
          "Verifica se a captação não prejudica poços vizinhos nem o aquífero.",
          "Emite a outorga com vazão, regime de bombeamento e prazo."
        ],
        warning:
            "Usos isentos, prazos e documentos exigidos mudam de estado para estado. Confirme sempre a norma do órgão da sua região.",
        refs: [
          "Lei federal nº 9.433/1997, art. 12, II (Política Nacional de Recursos Hídricos)",
          "Lei estadual (MA) nº 8.149/2004, art. 11, II",
          "Resolução CONERH/MA nº 57/2019 (critérios gerais de outorga)",
          "Constituição Federal de 1988, art. 26, inciso I"
        ]),
    LibItem("Dados que o órgão analisa",
        "O processo reúne os dados do poço e do teste de bombeamento. Quanto mais completos e coerentes, mais rápida a análise.",
        base:
            "Os dados servem para responder três perguntas: (1) o poço produz a vazão pedida? (2) o nível da água aguenta esse bombeamento sem a bomba ficar seca? (3) há risco para poços vizinhos ou para o aquífero? Cada informação abaixo ajuda a responder uma delas.",
        steps: [
          "Localização: coordenadas e município.",
          "Perfil construtivo e litológico: profundidade, diâmetros, revestimento e seção filtrante (crivo).",
          "Teste de bombeamento: vazão de teste, NE, ND, tempo de bombeamento e recuperação.",
          "Equipamento: profundidade de instalação da bomba.",
          "Pedido: vazão requerida, horas por dia e finalidade.",
          "Qualidade da água, quando o órgão exigir."
        ],
        warning:
            "Use o conversor de coordenadas da calculadora para deixar a localização no formato do formulário.",
        refs: [
          "ABNT NBR 12212 (projeto de poço tubular)",
          "ABNT NBR 12244 (construção de poço tubular)",
          "Feitosa et al. (orgs.), Hidrogeologia: conceitos e aplicações, CPRM"
        ]),
    LibItem("Nível estático (NE)",
        "É onde a água está quando ninguém está bombeando: a profundidade do lençol com o poço em repouso.",
        base:
            "O NE é a distância entre a boca do revestimento (ponto de referência) e a superfície da água no poço, depois que o nível se estabiliza. Ele muda com a chuva, a seca e o bombeamento de poços vizinhos, por isso anote sempre data e hora. É medido com a sonda elétrica de nível. Em hidrogeologia, o NE permite calcular a carga hidráulica (h), que indica para onde a água subterrânea flui.",
        steps: [
          "Desligue a bomba e aguarde a recuperação total (12 a 24 h).",
          "Desça a sonda de nível até o contato com a água (o aparelho apita).",
          "Anote a profundidade a partir da boca do revestimento.",
          "Repita em outro horário para confirmar a estabilização."
        ],
        formula: "h = z − NE",
        vars: [
          "h = carga hidráulica (m)",
          "z = cota do ponto de referência (m)",
          "NE = nível estático (m)"
        ],
        example: "Cota de referência 120 m e NE de 13,4 m → h = 106,6 m.",
        warning:
            "Meça sempre do mesmo ponto de referência. Se a boca do poço tem uma altura acima do terreno, informe isso.",
        refs: [
          "Feitosa et al. (orgs.), Hidrogeologia: conceitos e aplicações, CPRM",
          "Driscoll, F. G., Groundwater and Wells"
        ]),
    LibItem("Nível dinâmico (ND) e rebaixamento (s)",
        "ND é onde a água fica no fim do bombeamento. O rebaixamento (s) é quanto o nível desceu em relação ao NE.",
        base:
            "Quando a bomba liga, o nível cai rápido no começo e vai desacelerando. Se ele se estabiliza, o poço está em equilíbrio com o que o aquífero consegue fornecer naquela vazão. Se continua caindo, o aquífero está cedendo água do próprio armazenamento e o poço pode não sustentar essa vazão por muito tempo. Por isso o órgão olha o ND junto com o tempo de teste.",
        steps: [
          "Ligue a bomba com vazão constante e conhecida.",
          "Meça o nível em intervalos crescentes (1, 5, 10, 20, 30, 60 min…).",
          "Continue até o nível parar de cair.",
          "Registre o ND junto com a vazão do teste (VT)."
        ],
        formula: "s = ND − NE",
        vars: [
          "s = rebaixamento (m)",
          "ND = nível dinâmico (m)",
          "NE = nível estático (m)"
        ],
        example: "NE 13,4 m e ND 18,81 m → s = 5,41 m.",
        warning: "Nível que não estabiliza é sinal de alerta para a outorga.",
        refs: [
          "Driscoll, F. G., Groundwater and Wells",
          "Todd, D. K. e Mays, L. W., Groundwater Hydrology"
        ]),
    LibItem("Vazão de teste (VT) e vazão requerida (VR)",
        "VT é a vazão usada no teste. VR é a vazão que o usuário pede na outorga. O órgão confere se a VR cabe no que o teste comprovou.",
        base:
            "A vazão é o volume de água por tempo (m³/h). O teste só comprova o desempenho do poço na vazão em que foi feito. Pedir uma VR muito maior que a VT obriga a extrapolar, o que aumenta a incerteza, e por isso costuma exigir justificativa técnica ou um novo teste.",
        steps: [
          "Anote a VT medida no teste (m³/h).",
          "Defina a VR e as horas de bombeamento por dia.",
          "Calcule o volume diário.",
          "Compare VR e VT."
        ],
        formula: "Volume diário (m³) = VR × horas por dia",
        vars: [
          "VR = vazão requerida (m³/h)",
          "horas por dia = tempo de bombeamento diário (h)"
        ],
        example: "VR de 2 m³/h por 18 h → 36 m³/dia → 1.080 m³/mês.",
        refs: [
          "Resolução do órgão gestor (consulte a norma vigente do seu estado)"
        ]),
    LibItem("Vazão específica (VE)",
        "Mostra quanto o poço produz para cada metro que o nível desce. Quanto maior, mais produtivo é o poço.",
        base:
            "A VE é a vazão dividida pelo rebaixamento. Ela permite prever, de forma aproximada, o ND para outra vazão: ND' = VR / VE + NE. A previsão é linear e só é boa perto da vazão testada, porque em vazões maiores a turbulência e as perdas no próprio poço aumentam o rebaixamento e a VE diminui. Compare sempre VE de testes com a mesma duração.",
        formula: "VE = VT / s",
        vars: [
          "VE = vazão específica (m³/h/m)",
          "VT = vazão de teste (m³/h)",
          "s = rebaixamento (m)"
        ],
        example: "VT 2,49 m³/h e s 5,41 m → VE ≈ 0,46 m³/h/m.",
        warning: "Não extrapole a VE para vazões muito diferentes da testada.",
        refs: [
          "Driscoll, F. G., Groundwater and Wells",
          "Feitosa et al. (orgs.), Hidrogeologia: conceitos e aplicações, CPRM"
        ]),
    LibItem("Posição da bomba e seção filtrante (crivo)",
        "A bomba deve ficar sempre dentro da água, e o nível não deve descer abaixo do início do filtro.",
        base:
            "O ND' previsto para a vazão pedida é comparado com a profundidade da bomba e com o topo do crivo. Bomba acima do ND' aspira ar e queima. Nível abaixo do topo do crivo expõe o filtro ao ar, o que pode acelerar a incrustação e a corrosão. A folga mínima de segurança costuma ser definida pelo órgão gestor ou pelo fabricante da bomba.",
        steps: [
          "Calcule o ND' para a VR pedida: ND' = VR / VE + NE.",
          "Confira se a bomba está abaixo do ND', com folga.",
          "Confira se o ND' fica acima do topo do crivo.",
          "Se não ficar, reduza a VR ou aprofunde a bomba (se o poço permitir)."
        ],
        formula: "ND' = VR / VE + NE",
        vars: [
          "ND' = nível dinâmico previsto (m)",
          "VR = vazão requerida (m³/h)",
          "VE = vazão específica (m³/h/m)"
        ],
        refs: [
          "ABNT NBR 12212 (projeto de poço tubular)",
          "Manual do fabricante da bomba"
        ]),
    LibItem("Transmissividade (T)",
        "Mede a facilidade com que o aquífero deixa a água passar em toda a sua espessura. Quanto maior, melhor o aquífero.",
        base:
            "A transmissividade é a condutividade hidráulica (K) multiplicada pela espessura saturada (b): T = K · b. Ela é obtida interpretando o teste de bombeamento. O método de Cooper-Jacob (1946) é uma simplificação da solução de Theis (1935): em um gráfico de rebaixamento × log do tempo, os pontos formam uma reta, e a inclinação (Δs por ciclo logarítmico) dá o valor de T.",
        steps: [
          "Faça o teste com vazão constante (Q).",
          "Monte o gráfico de rebaixamento × tempo, com o tempo em escala logarítmica.",
          "Meça Δs: a queda do nível em um ciclo logarítmico (por exemplo, de 10 a 100 min).",
          "Aplique a fórmula de Cooper-Jacob."
        ],
        formula: "T = 0,183 · Q / Δs",
        vars: [
          "T = transmissividade (m²/h)",
          "Q = vazão do teste (m³/h)",
          "Δs = rebaixamento por ciclo logarítmico (m)"
        ],
        example:
            "Q = 10 m³/h e Δs = 1,2 m → T = 0,183 × 10 / 1,2 ≈ 1,5 m²/h (cerca de 37 m²/dia).",
        warning:
            "A reta só vale para tempos suficientemente longos (u pequeno, em geral u < 0,05). Em poço bombeado sem poço de observação, o resultado é aproximado, pois as perdas no próprio poço afetam o rebaixamento.",
        refs: [
          "Cooper, H. H. e Jacob, C. E. (1946)",
          "Theis, C. V. (1935)",
          "Todd, D. K. e Mays, L. W., Groundwater Hydrology"
        ]),
    LibItem("Interferência entre poços",
        "Quando um poço bombeia, o nível cai também ao redor dele. Poços próximos podem \"puxar água um do outro\".",
        base:
            "Ao redor de um poço em bombeamento forma-se o cone de rebaixamento: o nível é mais baixo junto ao poço e vai subindo com a distância. Se os cones de dois poços se sobrepõem, o rebaixamento se soma e a produção de ambos pode cair. Quanto maior a vazão e o tempo de bombeamento, e menor a transmissividade, maior e mais profundo é o cone. O desenho do cone no app é ilustrativo; o raio de influência não é calculado.",
        steps: [
          "Localize os poços vizinhos (use o mapa do app).",
          "Observe a distância entre eles.",
          "Verifique se os vizinhos têm outorga ou uso registrado.",
          "Se houver risco, o órgão pode pedir monitoramento ou reduzir a vazão."
        ],
        warning:
            "Para avaliar interferência de verdade é preciso usar T, S e as vazões e distâncias, com a equação de Theis ou programa específico.",
        refs: [
          "Theis, C. V. (1935)",
          "Todd, D. K. e Mays, L. W., Groundwater Hydrology"
        ]),
    LibItem("Coordenadas e datum",
        "A localização do poço precisa estar certa e no formato pedido. Um erro de sinal coloca o poço em outro lugar do mapa.",
        base:
            "A mesma posição pode ser escrita em graus decimais, em graus-minutos-segundos (GMS) ou em UTM. O datum é o modelo da Terra usado nas medidas. No Brasil o sistema geodésico oficial é o SIRGAS 2000, praticamente igual ao WGS84 do GPS para esse tipo de uso. Informe no processo qual datum foi usado.",
        steps: [
          "Anote a coordenada do GPS no formato que o aparelho mostra.",
          "Converta para o formato exigido usando o conversor do app.",
          "Confira no mapa se o ponto caiu no terreno certo.",
          "Informe o datum usado."
        ],
        formula: "Graus decimais = G + M/60 + S/3600",
        vars: ["G = graus", "M = minutos", "S = segundos"],
        example:
            "3° 30' 36\" S → 3 + 30/60 + 36/3600 = 3,51° (S é negativo: −3,51°).",
        warning:
            "No Brasil a latitude é negativa no hemisfério Sul e a longitude é negativa a Oeste. Com o sinal trocado, o ponto cai no oceano ou em outro país.",
        refs: [
          "IBGE: SIRGAS 2000, sistema geodésico de referência oficial no Brasil"
        ]),
  ],
  "Volumes de água": [
    LibItem("Volume diário, mensal e anual",
        "Projeta quanto de água será captada, a partir da vazão pedida e das horas de funcionamento da bomba.",
        base:
            "É uma conta direta: vazão × tempo. O resultado é o volume máximo que o usuário pede para captar, e é com ele que o órgão compara a capacidade do aquífero e a demanda de outros usuários. Por convenção, usa-se o mês de 30 dias e o ano de 365 dias.",
        steps: [
          "Defina a vazão requerida (VR) em m³/h.",
          "Defina as horas de operação por dia.",
          "Calcule o volume diário e depois o mensal e o anual."
        ],
        formula:
            "Diário = VR × horas/dia · Mensal = diário × 30 · Anual = diário × 365",
        example: "2 m³/h por 18 h → 36 m³/dia → 1.080 m³/mês → 13.140 m³/ano.",
        refs: ["Norma de outorga do órgão gestor (consulte a vigente)"]),
  ],
  "Tipos de teste de bombeamento": [
    LibItem("Teste de rebaixamento",
        "Bombeia-se com uma vazão fixa e mede-se quanto o nível cai até ele estabilizar.",
        base:
            "É o teste mais pedido para outorga. Em vazão constante, o nível é medido em intervalos crescentes de tempo (mais frequentes no começo, quando o nível muda rápido). Existe também o teste escalonado, com degraus de vazão crescente, usado para avaliar a eficiência do poço e as perdas de carga. A duração exigida varia conforme o órgão gestor e a norma aplicável.",
        steps: [
          "Escolha uma vazão de bombeamento fixa.",
          "Meça o nível em intervalos crescentes de tempo.",
          "Continue até estabilizar (ND), em geral de 4 a 24 h, conforme exigência."
        ],
        warning:
            "Mantenha a vazão realmente constante e meça também a vazão durante o teste, não só o nível.",
        refs: [
          "ABNT NBR 12244 (construção de poço tubular)",
          "Driscoll, F. G., Groundwater and Wells"
        ]),
    LibItem("Teste de recuperação",
        "Depois de desligar a bomba, mede-se como o nível volta ao NE. Serve para conferir o teste de rebaixamento.",
        base:
            "A recuperação é medida desde o instante em que a bomba é desligada (t' = 0). Num gráfico do rebaixamento residual (s') contra o log de t/t', os pontos também formam uma reta, e a mesma fórmula de Cooper-Jacob estima T. Como a vazão da recuperação é nula, o resultado é pouco afetado por oscilações de vazão no bombeamento. Se o nível não volta perto do NE, pode haver superexplotação ou interferência.",
        steps: [
          "Desligue a bomba ao final do teste de rebaixamento (t' = 0).",
          "Meça o nível em intervalos regulares (1, 2, 5, 10, 20, 30, 60 min…).",
          "Continue até o nível se aproximar do NE original."
        ],
        formula: "T = 0,183 · Q / Δs'",
        vars: [
          "Δs' = queda do rebaixamento residual por ciclo logarítmico de t/t' (m)",
          "Q = vazão do bombeamento anterior (m³/h)"
        ],
        refs: [
          "Theis, C. V. (1935), método da recuperação",
          "Todd, D. K. e Mays, L. W., Groundwater Hydrology"
        ]),
    LibItem("Poço jorrante",
        "É o poço em que a água sobe sozinha acima do terreno, por pressão do aquífero (artesiano).",
        base:
            "Acontece em aquífero confinado, quando o nível de pressão (nível potenciométrico) está acima da superfície do terreno. A água jorra sem bomba. Mesmo assim a vazão deve ser controlada, porque o jorro contínuo e sem controle desperdiça água e reduz a pressão do aquífero ao longo do tempo.",
        steps: [
          "Meça a vazão de jorro natural na boca do poço.",
          "Meça a pressão com manômetro, se possível.",
          "Registre a vazão em intervalos para ver se ela cai com o tempo."
        ],
        refs: [
          "Feitosa et al. (orgs.), Hidrogeologia: conceitos e aplicações, CPRM"
        ]),
  ],
  "Sustentabilidade do poço": [
    LibItem("Como calcular, passo a passo",
        "Verifica se a vazão pedida pode ser captada sem esgotar a coluna de água do poço.",
        base:
            "O cálculo compara a vazão requerida (VR) com uma vazão máxima sustentável (VM). A VM usa a coluna de água disponível (CA) e deixa uma margem de segurança de 30% para que a bomba não fique exposta. Esse é o critério adotado pelo HidroAnálise; não é uma fórmula universal, e o órgão gestor pode adotar outros critérios.",
        steps: [
          "VE = VT / (ND − NE).",
          "ND' = (VR / VE) + NE.",
          "CA = P − NE.",
          "PA = (P − ND') / CA × 100.",
          "VM = [P − (CA × 0,3) − NE] × VE.",
          "Se VR ≤ VM, o poço é sustentável para essa vazão."
        ],
        formula: "VM = [P − 0,3 · CA − NE] × VE",
        vars: [
          "P = profundidade do poço (m)",
          "CA = coluna de água = P − NE (m)",
          "PA = permanência de água (%)",
          "VM = vazão máxima sustentável (m³/h)"
        ],
        warning:
            "A margem de 30% é uma escolha de projeto: ajuste conforme a norma local. O resultado não substitui o laudo de um profissional habilitado.",
        refs: [
          "Critério adotado no HidroAnálise",
          "Driscoll, F. G., Groundwater and Wells"
        ]),
  ],
};

const glossary = <GlossTerm>[
  GlossTerm(
      "Hidrologia e hidráulica",
      "Nível estático (NE)",
      "Profundidade da água no poço em repouso, medida a partir da boca do revestimento.",
      ["Nível dinâmico", "Rebaixamento"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Nível dinâmico (ND)",
      "Profundidade da água ao final do bombeamento, com o nível estabilizado.",
      ["Nível estático", "Rebaixamento"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Rebaixamento (s)",
      "Diferença entre o nível dinâmico e o estático: s = ND − NE.",
      ["ND", "NE"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Vazão específica (VE)",
      "Vazão produzida por metro de rebaixamento (m³/h/m). Indica a produtividade do poço.",
      ["Rebaixamento"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Transmissividade (T)",
      "Capacidade do aquífero de transmitir água em toda a sua espessura saturada (m²/h ou m²/dia).",
      ["Cooper-Jacob", "Aquífero"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Coeficiente de armazenamento (S)",
      "Volume de água liberado por unidade de área e por unidade de queda da carga hidráulica. Adimensional.",
      ["Aquífero confinado"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Cone de rebaixamento",
      "Superfície em forma de funil que o nível da água forma ao redor de um poço em bombeamento.",
      ["Interferência"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Cooper-Jacob",
      "Método simplificado para interpretar teste de bombeamento: T = 0,183·Q/Δs, usando o tempo em escala logarítmica.",
      ["Transmissividade"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Interferência entre poços",
      "Sobreposição de cones de rebaixamento de poços próximos, que reduz a produção de ambos.",
      ["Cone de rebaixamento"]),
  GlossTerm(
      "Hidrologia e hidráulica",
      "Recuperação",
      "Retorno do nível da água ao nível estático após o desligamento da bomba.",
      ["Teste de bombeamento"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Aquífero",
      "Formação geológica capaz de armazenar e transmitir água em quantidade aproveitável.",
      ["Porosidade", "Permeabilidade"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Aquífero livre",
      "Aquífero cujo topo é o próprio nível da água, sujeito à pressão atmosférica; recarregado diretamente pela superfície.",
      ["Aquífero confinado"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Aquífero confinado",
      "Aquífero limitado acima e abaixo por camadas pouco permeáveis; a água fica sob pressão e pode ser jorrante.",
      ["Poço jorrante"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Porosidade",
      "Proporção de vazios da rocha ou sedimento em relação ao volume total.",
      ["Permeabilidade"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Permeabilidade",
      "Facilidade com que a rocha deixa a água passar pelos seus vazios ou fraturas.",
      ["Porosidade"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Aquífero fraturado",
      "Aquífero em rocha cristalina onde a água circula por fraturas; vazões costumam ser baixas e irregulares.",
      ["Saprolito"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Saprolito",
      "Rocha alterada pelo intemperismo, entre o solo e a rocha sã; pode armazenar água.",
      ["Aquífero fraturado"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Perfil litológico",
      "Descrição das camadas atravessadas na perfuração, com tipo de material e profundidades de topo e base.",
      ["Perfil construtivo"]),
  GlossTerm(
      "Geologia e hidrogeologia",
      "Formação geológica",
      "Unidade de rocha com características próprias, reconhecida e mapeada (ex.: Itapecuru, Corda, Sambaíba).",
      ["Perfil litológico"]),
  GlossTerm(
      "Construção e equipamentos",
      "Crivo (seção filtrante)",
      "Trecho do revestimento com aberturas que permite a entrada da água do aquífero no poço.",
      ["Pré-filtro"]),
  GlossTerm(
      "Construção e equipamentos",
      "Pré-filtro",
      "Cascalho selecionado colocado entre o crivo e a parede do furo para reter finos.",
      ["Crivo"]),
  GlossTerm(
      "Construção e equipamentos",
      "Revestimento",
      "Tubulação que sustenta as paredes do furo e conduz a água até a superfície.",
      ["Cimentação"]),
  GlossTerm(
      "Construção e equipamentos",
      "Cimentação (laje de proteção)",
      "Vedação do espaço entre furo e revestimento para impedir a entrada de contaminantes.",
      ["Revestimento"]),
  GlossTerm(
      "Construção e equipamentos",
      "Perfil construtivo",
      "Desenho do poço com diâmetros, profundidades, revestimento, filtros e pré-filtro.",
      ["Perfil litológico"]),
  GlossTerm(
      "Construção e equipamentos",
      "Teste de bombeamento",
      "Ensaio com vazão controlada, medindo o nível ao longo do tempo, para avaliar o poço e o aquífero.",
      ["Recuperação"]),
  GlossTerm(
      "Outorga e gestão",
      "Outorga de direito de uso",
      "Ato administrativo que autoriza o uso da água por prazo determinado, com condições de vazão e finalidade.",
      ["Vazão requerida"]),
  GlossTerm(
      "Outorga e gestão",
      "Vazão requerida (VR)",
      "Vazão solicitada pelo usuário no pedido de outorga.",
      ["Vazão de teste"]),
  GlossTerm("Outorga e gestão", "Vazão de teste (VT)",
      "Vazão mantida durante o teste de bombeamento.", ["Vazão requerida"]),
  GlossTerm(
      "Outorga e gestão",
      "Usos insignificantes (isentos)",
      "Captações de pequeno volume que a norma do órgão gestor dispensa de outorga, mas podem exigir cadastro.",
      ["Cadastro"]),
  GlossTerm(
      "Outorga e gestão",
      "Cadastro de poço",
      "Registro das informações do poço junto ao órgão gestor ou ao SIAGAS.",
      ["SIAGAS"]),
  GlossTerm(
      "Outorga e gestão",
      "SIAGAS",
      "Sistema de Informações de Águas Subterrâneas, do Serviço Geológico do Brasil.",
      ["Cadastro de poço"]),
  GlossTerm(
      "Qualidade da água",
      "Condutividade elétrica",
      "Medida da capacidade da água de conduzir corrente; indica o teor de sais dissolvidos.",
      ["STD"]),
  GlossTerm(
      "Qualidade da água",
      "Sólidos totais dissolvidos (STD)",
      "Quantidade de substâncias dissolvidas na água, em mg/L.",
      ["Condutividade elétrica"]),
];

const normas = <Norma>[
  Norma(
      "Lei federal",
      "Federal",
      "Lei nº 9.433, de 8/1/1997",
      "Institui a Política Nacional de Recursos Hídricos e o Sistema Nacional de Gerenciamento de Recursos Hídricos. O art. 12, II, sujeita à outorga a extração de água de aquífero subterrâneo para consumo final ou insumo de processo produtivo.",
      "Vigente", [
    NormaLink("Texto no Planalto (oficial)",
        "https://planalto.gov.br/ccivil_03/leis/l9433.htm")
  ]),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CNRH nº 15, de 11/1/2001",
      "Estabelece diretrizes gerais para a gestão de águas subterrâneas.",
      "Conferir vigência",
      [
        NormaLink("Registro FAOLEX/LEAP",
            "https://leap.unep.org/en/countries/br/national-legislation/resolution-cnrh-no-15-establishing-general-guidelines-management"),
        NormaLink("Coletânea CNRH (7ª ed.)",
            "https://www.comitespcj.org.br/images/Download/CNRH_Conjunto-Normas-Legais_7-Edicao.pdf")
      ],
      "Procure também o texto no site do CNRH/MDR."),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CNRH nº 16, de 8/5/2001",
      "Dispõe sobre a outorga de direito de uso de recursos hídricos (critérios gerais de outorga).",
      "Conferir vigência", [
    NormaLink(
        "Texto (Legisweb)", "https://www.legisweb.com.br/legislacao/?id=97757"),
    NormaLink("PDF (PROGESTÃO/ANA)",
        "https://progestao.ana.gov.br/destaque-superior/eventos/oficinas-de-intercambio-1/outorga/sao-luis-2019/res-cnrh-16_2001_criterios_gerais_outorga.pdf")
  ]),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CNRH nº 22, de 24/5/2002",
      "Diretrizes para que os Planos de Recursos Hídricos tratem das águas subterrâneas: caracterização dos aquíferos, balanço hídrico, recarga e reservas, monitoramento e proteção (publicada no DOU em 4/7/2002).",
      "Conferir vigência",
      [
        NormaLink("Texto (PDF)",
            "https://comitespcj.org.br/wp-content/uploads/2025/03/resol_22_2002_CNRH.pdf")
      ],
      "A ementa oficial não constava na página consultada; o resumo vem do texto."),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CNRH nº 92, de 5/11/2008",
      "Estabelece critérios e procedimentos gerais para proteção e conservação das águas subterrâneas no território brasileiro (publicada no DOU em 4/2/2009).",
      "Conferir vigência", [
    NormaLink(
        "Texto (Legisweb)", "https://www.legisweb.com.br/legislacao/?id=107829")
  ]),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CNRH nº 107, de 13/4/2010",
      "Orientações e critérios para planejar, instalar e operar a rede nacional de monitoramento qualitativo e quantitativo das águas subterrâneas.",
      "Conferir vigência",
      [
        NormaLink("Texto (Normas Brasil)",
            "https://www.normasbrasil.com.br/norma/resolucao-107-2010_112740.html"),
        NormaLink("PDF",
            "https://comitespcj.org.br/wp-content/uploads/2025/03/resol_107_2010_CNRH.pdf")
      ],
      "Resumo em paráfrase: confira a ementa oficial."),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CONAMA nº 396, de 3/4/2008",
      "Dispõe sobre a classificação e diretrizes ambientais para o enquadramento das águas subterrâneas (publicada no DOU em 7/4/2008). O Anexo I traz os valores máximos permitidos por uso.",
      "Conferir vigência", [
    NormaLink("Texto (Legisweb)",
        "https://www.legisweb.com.br/legislacao/?id=108784"),
    NormaLink("PDF no IBAMA",
        "https://www.ibama.gov.br/sophia/cnia/legislacao/MMA/RE0396-030408.PDF")
  ]),
  Norma(
      "Resolução",
      "Federal",
      "Resolução CONAMA nº 420, de 28/12/2009",
      "Dispõe sobre critérios e valores orientadores de qualidade do solo quanto à presença de substâncias químicas e estabelece diretrizes para o gerenciamento de áreas contaminadas (publicada no DOU em 30/12/2009). Cita também as águas subterrâneas.",
      "Conferir vigência", [
    NormaLink("Texto (Legisweb)",
        "https://www.legisweb.com.br/legislacao/?id=111046"),
    NormaLink("PDF (CETESB)",
        "https://cetesb.sp.gov.br/solo/wp-content/uploads/sites/18/2014/12/CONAMA-420-09.pdf")
  ]),
  Norma(
      "Portaria",
      "Federal",
      "Portaria GM/MS nº 888, de 4/5/2021",
      "Procedimentos de controle e vigilância da qualidade da água para consumo humano e padrão de potabilidade (altera o Anexo XX da Portaria de Consolidação GM/MS nº 5/2017).",
      "Conferir vigência",
      [
        NormaLink("PDF da portaria",
            "https://cecol.fsp.usp.br/dcms/app/webroot/fck/file/PORTARIA%20GM-MS-888%20DE%204%20DE%20MAIO%20DE%202021-Vigil%c3%a2ncia%20%c3%81gua.pdf")
      ],
      "Não abri este documento para conferir a ementa; confirme a versão atual no site do Ministério da Saúde."),
  Norma(
      "Norma técnica",
      "ABNT",
      "ABNT NBR 12212 – Projeto de poço tubular para captação de água subterrânea",
      "Procedimento para projeto de poço tubular. Norma paga: consulte a versão vigente no catálogo da ABNT.",
      "Conferir versão", [
    NormaLink("Página da norma (loja)",
        "https://www.normas.com.br/visualizar/abnt-nbr-nm/5605/nbr12212-projeto-de-poco-tubular-para-captacao-de-agua-subterranea-procedimento")
  ]),
  Norma(
      "Norma técnica",
      "ABNT",
      "ABNT NBR 12244 – Construção de poço tubular para captação de água subterrânea",
      "Procedimento para construção de poço tubular. Norma paga: consulte a versão vigente no catálogo da ABNT.",
      "Conferir versão", [
    NormaLink("Página da norma (loja)",
        "https://www.normas.com.br/visualizar/abnt-nbr-nm/6214/nbr12244-poco-tubular-construcao-de-poco-tubular-para-captacao-de-agua-subterranea")
  ]),
  Norma(
      "Lei estadual",
      "Maranhão",
      "Lei nº 8.149, de 15/6/2004 (MA)",
      "Dispõe sobre a Política Estadual de Recursos Hídricos e o Sistema de Gerenciamento Integrado de Recursos Hídricos. A Seção III (arts. 9º a 16) trata da outorga; o art. 11, II, inclui a extração de água de aquífero subterrâneo para consumo final.",
      "Vigente", [
    NormaLink("Texto (PROGESTÃO/ANA)",
        "https://progestao.ana.gov.br/acoes-estados/ma/lei-no8-149-04_ma.pdf")
  ]),
  Norma(
      "Decreto",
      "Maranhão",
      "Decreto nº 34.847, de 14/5/2019 (MA)",
      "Regulamenta a Lei nº 8.149/2004. Revogou o Decreto nº 28.008/2012.",
      "Conferir vigência", [
    NormaLink("Texto (Legisweb)",
        "https://www.legisweb.com.br/legislacao/?id=377721"),
    NormaLink("Texto (Normas Brasil)",
        "https://www.normasbrasil.com.br/norma/decreto-34847-2019-ma_377721.html")
  ]),
  Norma(
      "Resolução",
      "Maranhão",
      "Resolução CONERH nº 57, de 21/5/2019 (MA)",
      "Estabelece os critérios gerais para a outorga de direito de uso de recursos hídricos (DOE de 23/5/2019). Para poços: Autorização de Perfuração (art. 4º) e depois a outorga (art. 5º); outorga simplificada para captação subterrânea de até 5 m³/dia (art. 8º, II); decisão do órgão em até 120 dias (art. 28); outorga de até 35 anos (art. 22); renovação pedida com 90 dias de antecedência (art. 31).",
      "Conferir vigência",
      [
        NormaLink("Texto (Normas Brasil)",
            "https://www.normasbrasil.com.br/norma/resolucao-57-2019-ma_377937.html")
      ],
      "O art. 8º, §1º traz limites operacionais (1,8 m³/h e 12 h/dia) que não coincidem com o teto de 5 m³/dia do inciso II: leia o texto oficial. A resolução não descreve o teste de bombeamento."),
  Norma(
      "Portaria",
      "Maranhão",
      "Portaria SEMA nº 69, de 15/6/2020 (MA)",
      "Dispõe sobre o Check List de Recursos Hídricos: documentos exigidos para Autorização de Perfuração de Poços, Outorga e outras intervenções (DOE de 24/7/2020). Para perfuração: documentação geral, formulários e Estudo Hidrogeológico (Anexo IV); análise mínima da água subterrânea no art. 19, §2º.",
      "Conferir vigência",
      [
        NormaLink("Texto (Normas Brasil)",
            "https://www.normasbrasil.com.br/norma/portaria-69-2020-ma_399104.html"),
        NormaLink("Texto (Legisweb)",
            "https://www.legisweb.com.br/legislacao/?id=399104")
      ],
      "Os anexos (formulários e Estudo Hidrogeológico) não apareciam no texto consultado; confirme na SEMA."),
  Norma(
      "Resolução",
      "Maranhão",
      "Resolução CONERH nº 104, de 17/12/2020 (MA)",
      "Aprova o Plano Estadual de Recursos Hídricos do Maranhão (PERH-MA); publicada no DOE em 22/12/2020.",
      "Conferir vigência", [
    NormaLink("Texto (Normas Brasil)",
        "https://www.normasbrasil.com.br/norma/resolucao-104-2020-ma_406998.html")
  ]),
  Norma(
      "Decreto",
      "Maranhão",
      "Decreto nº 28.008, de 30/1/2012 (MA)",
      "Regulamentava a Lei nº 8.149/2004 e a Lei nº 5.405/1992 quanto às águas subterrâneas (outorga nos arts. 26 a 47). Foi revogado pelo Decreto nº 34.847/2019; consta aqui só como histórico, pois outorgas antigas podem citá-lo.",
      "Revogada", [
    NormaLink("Texto (Normas Brasil)",
        "https://www.normasbrasil.com.br/norma/decreto-28008-2012-ma_236897.html")
  ]),
];

// ======================================================= visual
const _blue = Color(0xFF2F7BF6);
const _gold = Color(0xFFE0B84C);
const _grad = LinearGradient(colors: [AppColors.cyan, _blue]);

String _norm(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const pa = 'aaaaaeeeeiiiiooooouuuuc';
  var r = s.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], pa[i]);
  }
  return r;
}

bool _hit(String q, String txt) {
  final t = _norm(txt);
  return _norm(q).split(' ').where((w) => w.isNotEmpty).every(t.contains);
}

class LibEntry {
  const LibEntry(this.cat, this.item);
  final String cat;
  final LibItem item;
}

Future<void> _abrir(BuildContext context, String url) async {
  final msg = ScaffoldMessenger.of(context);
  final ok =
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok)
    msg.showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')));
}

class _GradButton extends StatelessWidget {
  const _GradButton(this.label, this.onTap, {this.icon, this.iconLeft = false});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool iconLeft;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap != null ? 1 : .35,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
              gradient: _grad, borderRadius: BorderRadius.circular(14)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null && iconLeft) ...[
                  Icon(icon, size: 18, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                if (icon != null && !iconLeft) ...[
                  const SizedBox(width: 6),
                  Icon(icon, size: 18, color: Colors.white),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _tag(String t, Color c) => Container(
      margin: const EdgeInsets.only(right: 6, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
          color: c.withAlpha(40), borderRadius: BorderRadius.circular(20)),
      child: Text(t,
          style:
              TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c)),
    );

// ======================================================= tela principal
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.onHome});

  /// Se informado, a seta de voltar da aba Conceitos chama isto (ex.: ir à aba Início).
  final VoidCallback? onHome;
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _q = TextEditingController();
  final _chipScroll = ScrollController();
  int _tab = 0; // 0 conceitos, 1 glossário, 2 normas
  String? _cat;
  String _letter = '';

  static const _tabs = ['Conceitos', 'Glossário', 'Normas'];
  static const _hints = [
    'Buscar: NE, vazão específica, outorga, crivo…',
    'Buscar termo: crivo, aquífero, transmissividade…',
    'Buscar norma: outorga, poço, águas subterrâneas…',
  ];

  @override
  void dispose() {
    _q.dispose();
    _chipScroll.dispose();
    super.dispose();
  }

  void _setTab(int i) => setState(() {
        _tab = i;
        _cat = null;
        _letter = '';
        _q.clear();
      });

  List<String> get _cats {
    if (_tab == 0) return library.keys.toList();
    if (_tab == 1) return {for (final g in glossary) g.cat}.toList();
    return {for (final n in normas) n.tipo}.toList();
  }

  List<LibEntry> get _conceitos => [
        for (final e in library.entries)
          for (final it in e.value)
            if ((_cat == null || e.key == _cat) &&
                _hit(
                    _q.text,
                    [
                      it.title,
                      it.summary,
                      it.base ?? '',
                      it.warning ?? '',
                      it.example ?? '',
                      it.formula ?? '',
                      e.key,
                      ...it.steps,
                      ...it.refs,
                    ].join(' ')))
              LibEntry(e.key, it)
      ];

  List<GlossTerm> get _glossBase => [
        for (final g in glossary)
          if ((_cat == null || g.cat == _cat) &&
              _hit(_q.text,
                  '${g.cat} ${g.term} ${g.def} ${g.related.join(' ')}'))
            g
      ];

  List<Norma> get _normas => [
        for (final n in normas)
          if ((_cat == null || n.tipo == _cat) &&
              _hit(_q.text,
                  '${n.tipo} ${n.orgao} ${n.titulo} ${n.desc} ${n.status}'))
            n
      ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: (Navigator.of(context).canPop() ||
                _tab != 0 ||
                widget.onHome != null)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Voltar',
                onPressed: () {
                  if (_tab != 0) {
                    _setTab(0);
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).maybePop();
                  } else {
                    widget.onHome?.call();
                  }
                },
              )
            : null,
        title: const Text('Biblioteca'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(children: [
            _tabBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _q,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _hints[_tab],
                  prefixIcon: const Icon(Icons.search, color: AppColors.cyan),
                  suffixIcon: _q.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_q.clear)),
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            // filtros em uma linha, com barra de rolagem visível embaixo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Scrollbar(
                controller: _chipScroll,
                thumbVisibility: true,
                thickness: 6,
                radius: const Radius.circular(6),
                child: SingleChildScrollView(
                  controller: _chipScroll,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(children: [
                    _chip('Todos', _cat == null,
                        () => setState(() => _cat = null)),
                    for (final c in _cats)
                      _chip(c, _cat == c, () => setState(() => _cat = c)),
                  ]),
                ),
              ),
            ),
            Expanded(child: _body(p)),
          ]),
        ),
      ),
    );
  }

  Widget _tabBar() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            for (var i = 0; i < _tabs.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => _setTab(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        gradient: _tab == i ? _grad : null,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(_tabs[i],
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: _tab == i
                                ? Colors.white
                                : Theme.of(context).hintColor)),
                  ),
                ),
              ),
          ]),
        ),
      );

  Widget _chip(String t, bool sel, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: sel ? _grad : null,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                  color: sel ? Colors.transparent : const Color(0x5522D3EE)),
            ),
            child: Text(t,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppColors.cyan)),
          ),
        ),
      );

  Widget _count(int n, String um, String plural, Palette p) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('$n ${n == 1 ? um : plural}',
              style: TextStyle(color: p.muted, fontSize: 12)),
        ),
      );

  Widget _empty(Palette p) =>
      Center(child: Text('Nada encontrado.', style: TextStyle(color: p.muted)));

  Widget _body(Palette p) {
    if (_tab == 0) return _bodyConceitos(p);
    if (_tab == 1) return _bodyGlossario(p);
    return _bodyNormas(p);
  }

  // ---------------------------------------------------- conceitos
  Widget _bodyConceitos(Palette p) {
    final list = _conceitos;
    return Column(children: [
      _count(list.length, 'tópico', 'tópicos', p),
      Expanded(
        child: list.isEmpty
            ? _empty(p)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final e = list[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              LibraryReader(entries: list, start: i))),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                gradient: _grad,
                                borderRadius: BorderRadius.circular(12)),
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.cat.toUpperCase(),
                                      style: const TextStyle(
                                          fontSize: 9.5,
                                          letterSpacing: .8,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.cyan)),
                                  const SizedBox(height: 2),
                                  Text(e.item.title,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(e.item.summary,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: p.muted,
                                          fontSize: 12,
                                          height: 1.35)),
                                ]),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.cyan),
                        ]),
                      ),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  // ---------------------------------------------------- glossário
  Widget _bodyGlossario(Palette p) {
    final base = _glossBase;
    String ini(GlossTerm g) => _norm(g.term)[0].toUpperCase();
    final letters = ({for (final g in glossary) ini(g)}.toList()..sort());
    final avail = {for (final g in base) ini(g)};
    final list = [
      for (final g in base)
        if (_letter.isEmpty || ini(g) == _letter) g
    ]..sort((a, b) => _norm(a.term).compareTo(_norm(b.term)));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Wrap(spacing: 4, runSpacing: 4, children: [
          _letterBtn(
              'A–Z', _letter.isEmpty, true, () => setState(() => _letter = '')),
          for (final l in letters)
            _letterBtn(l, _letter == l, avail.contains(l),
                () => setState(() => _letter = l)),
        ]),
      ),
      _count(list.length, 'termo', 'termos', p),
      Expanded(
        child: list.isEmpty
            ? _empty(p)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final g = list[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _tag(g.cat, AppColors.cyan),
                            Text(g.term,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(g.def,
                                style: const TextStyle(
                                    fontSize: 13.5, height: 1.5)),
                            const SizedBox(height: 6),
                            Text('Veja também: ${g.related.join(' · ')}',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.muted,
                                    height: 1.4)),
                          ]),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  Widget _letterBtn(String t, bool on, bool enabled, VoidCallback tap) =>
      Opacity(
        opacity: enabled ? 1 : .25,
        child: GestureDetector(
          onTap: enabled ? tap : null,
          child: Container(
            constraints: const BoxConstraints(minWidth: 28),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: on ? AppColors.cyan : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: on ? AppColors.cyan : const Color(0x44FFFFFF)),
            ),
            child: Text(t,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: on ? const Color(0xFF001018) : null)),
          ),
        ),
      );

  // ---------------------------------------------------- normas
  Widget _bodyNormas(Palette p) {
    final list = _normas;
    return Column(children: [
      Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: _gold.withAlpha(30),
            borderRadius: BorderRadius.circular(12)),
        child: const Text(
            '🔗 Links conferidos em 27/11/2026. Normas mudam: confirme a versão vigente na fonte oficial antes de citar.',
            style: TextStyle(fontSize: 12, height: 1.4)),
      ),
      _count(list.length, 'documento', 'documentos', p),
      Expanded(
        child: list.isEmpty
            ? _empty(p)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final n = list[i];
                  final stCor = n.status == 'Revogada'
                      ? const Color(0xFFF87171)
                      : n.status == 'Vigente'
                          ? const Color(0xFF4ADE80)
                          : _gold;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(children: [
                              _tag(n.tipo, AppColors.cyan),
                              _tag(n.orgao, _gold),
                              _tag(n.status, stCor),
                            ]),
                            Text(n.titulo,
                                style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(n.desc,
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.muted,
                                    height: 1.45)),
                            if (n.nota != null) ...[
                              const SizedBox(height: 6),
                              Text('ℹ ${n.nota}',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: p.muted,
                                      height: 1.4)),
                            ],
                            const SizedBox(height: 10),
                            Wrap(spacing: 8, runSpacing: 8, children: [
                              for (final l in n.links)
                                OutlinedButton.icon(
                                  onPressed: () => _abrir(context, l.url),
                                  icon: const Icon(Icons.open_in_new, size: 15),
                                  label: Text(l.label,
                                      style: const TextStyle(fontSize: 12)),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.cyan,
                                      side: const BorderSide(
                                          color: Color(0x5522D3EE))),
                                ),
                            ]),
                          ]),
                    ),
                  );
                },
              ),
      ),
    ]);
  }
}

// ============================================ leitor (anterior / próximo)
class LibraryReader extends StatefulWidget {
  const LibraryReader({super.key, required this.entries, required this.start});
  final List<LibEntry> entries;
  final int start;
  @override
  State<LibraryReader> createState() => _LibraryReaderState();
}

class _LibraryReaderState extends State<LibraryReader> {
  late final PageController _pc = PageController(initialPage: widget.start);
  late int _i = widget.start;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int d) => _pc.animateToPage(_i + d,
      duration: const Duration(milliseconds: 280), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final n = widget.entries.length;
    return Scaffold(
      appBar: AppBar(title: Text('Tópico ${_i + 1} de $n')),
      body: Column(children: [
        LinearProgressIndicator(
          value: (_i + 1) / n,
          minHeight: 3,
          color: AppColors.cyan,
          backgroundColor: const Color(0x2222D3EE),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pc,
            itemCount: n,
            onPageChanged: (v) => setState(() => _i = v),
            itemBuilder: (_, k) => _page(widget.entries[k]),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Row(children: [
                  Expanded(
                      child: _GradButton(
                          'Anterior', _i > 0 ? () => _go(-1) : null,
                          icon: Icons.arrow_back, iconLeft: true)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _GradButton(
                          'Próximo', _i < n - 1 ? () => _go(1) : null,
                          icon: Icons.arrow_forward)),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: .4,
                color: AppColors.cyan)),
      );

  Widget _page(LibEntry e) {
    final p = Palette.of(context);
    final it = e.item;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tag(e.cat, AppColors.cyan),
            const SizedBox(height: 6),
            Text(it.title,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
            _label('💬 Em palavras simples'),
            Text(it.summary,
                style: TextStyle(color: p.muted, fontSize: 14.5, height: 1.55)),
            if (it.base != null) ...[
              _label('🔬 Base técnica'),
              Text(it.base!,
                  style: const TextStyle(fontSize: 14, height: 1.65)),
            ],
            if (it.steps.isNotEmpty) ...[
              _label('🧭 Passo a passo'),
              for (var k = 0; k < it.steps.length; k++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                              gradient: _grad, shape: BoxShape.circle),
                          child: Text('${k + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(it.steps[k],
                              style:
                                  const TextStyle(fontSize: 13.5, height: 1.5)),
                        )),
                      ]),
                ),
            ],
            if (it.formula != null) ...[
              _label('📐 Fórmula'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: const Color(0x1422D3EE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x5522D3EE))),
                child: SelectableText(it.formula!,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cyan)),
              ),
              for (final v in it.vars)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Text('• $v',
                      style: TextStyle(fontSize: 12.5, color: p.muted)),
                ),
            ],
            if (it.example != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0x1422D3EE),
                    borderRadius: BorderRadius.circular(12)),
                child: Text('🧮 Exemplo: ${it.example}',
                    style: const TextStyle(fontSize: 13.5, height: 1.5)),
              ),
            ],
            if (it.warning != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: _gold.withAlpha(30),
                    borderRadius: BorderRadius.circular(12)),
                child: Text('⚠ Atenção: ${it.warning}',
                    style: const TextStyle(fontSize: 13, height: 1.5)),
              ),
            ],
            if (it.refs.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              _label('📖 Referências'),
              for (final r in it.refs)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child:
                      Text(r, style: TextStyle(fontSize: 12, color: p.muted)),
                ),
              const SizedBox(height: 6),
              Text('Confira sempre a versão vigente das normas.',
                  style: TextStyle(fontSize: 11.5, color: p.muted)),
            ],
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }
}
