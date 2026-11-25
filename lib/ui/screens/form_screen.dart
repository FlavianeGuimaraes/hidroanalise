import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../domain/hydro_calc.dart';
import '../../domain/poco.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/dms_field.dart';
import '../widgets/layers_editor.dart';
import '../widgets/profile_and_simulation.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.original});
  final Poco? original; // null = novo poço
  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  static const _numKeys = [
    'depth',
    'drillDiam',
    'casingDiam',
    'pumpHeight',
    'crivo',
    'ne',
    'nd',
    'testFlow',
    'pumpTime',
    'reqFlow',
    'hoursDay',
    'population',
    'motorHP',
    'bombaEstagios'
  ];
  static const _txtKeys = [
    'name',
    'location',
    'motorMarca',
    'motorModelo',
    'motorTensao',
    'motorTipo',
    'bombaModelo'
  ];
  static const _testTypes = ['Rebaixamento', 'Recuperação', 'Jorrante'];
  static const _uses = [
    'Irrigação',
    'Abastecimento humano',
    'Industrial',
    'Dessedentação animal',
    'Outro'
  ];

  // Etapas do formulário (a última é a simulação do poço).
  static const _steps = [
    'Identificação',
    'Poço e teste',
    'Equipamento',
    'Camadas',
    'Resultados',
    'Simulação',
  ];
  int _step = 0;
  double? _lat, _lon; // coordenadas em graus decimais (editadas em °, ', ")
  final _scroll = ScrollController();

  late Poco _draft;
  final _c = <String, TextEditingController>{};

  String _trim(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void initState() {
    super.initState();
    _draft = widget.original?.copy() ??
        Poco({
          'use': 'Irrigação',
          'testType': 'Rebaixamento',
          'pumpTime': 24.0,
          'name': 'p${context.read<AppState>().projects.length + 1}',
        });
    _lat = _draft.lat;
    _lon = _draft.lon;
    for (final k in _numKeys) {
      final v = _draft.n(k);
      _c[k] = TextEditingController(text: v == null ? '' : _trim(v));
    }
    for (final k in _txtKeys) {
      _c[k] = TextEditingController(text: _draft.s(k));
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  /// Copia o que está nos campos para o rascunho (aceita vírgula).
  void _sync() {
    for (final k in _numKeys) {
      _draft.data[k] = double.tryParse(_c[k]!.text.trim().replaceAll(',', '.'));
    }
    for (final k in _txtKeys) {
      _draft.data[k] = _c[k]!.text;
    }
    _draft.data['lat'] = _lat;
    _draft.data['lon'] = _lon;
  }

  void _save() {
    _sync();
    context
        .read<AppState>()
        .saveProject(_draft, originalName: widget.original?.name);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir poço?'),
        content: Text(
            '"${widget.original!.name}" será removido. Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<AppState>().deleteProject(widget.original!);
      Navigator.pop(context);
    }
  }

  void _go(int i) {
    if (i < 0 || i >= _steps.length) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // ---- helpers de layout ----
  Widget _f(String key, String label, {bool number = true, IconData? icon}) =>
      IconField(
          controller: _c[key]!,
          label: label,
          number: number,
          icon: icon,
          onChanged: (_) => setState(() {}));

  Widget _row(Widget a, Widget b) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b)
      ]));

  Widget _one(Widget w) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: w);

  Widget _drop(String label, String value, List<String> items,
          ValueChanged<String> onChanged) =>
      DropdownButtonFormField<String>(
        value: items.contains(value) ? value : items.first,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final i in items)
            DropdownMenuItem(
                value: i, child: Text(i, overflow: TextOverflow.ellipsis))
        ],
        onChanged: (v) => setState(() => onChanged(v ?? items.first)),
      );

  // ---- indicador de etapas ----
  Widget _stepper() {
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _steps.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final on = i == _step, done = i < _step;
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _go(i),
            child: SizedBox(
              width: 76,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor:
                          on ? const Color(0xFF22D3EE) : Colors.transparent,
                      child: done
                          ? const Icon(Icons.check,
                              size: 15, color: Color(0xFF22D3EE))
                          : Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: on ? const Color(0xFF06111F) : null)),
                    ),
                    const SizedBox(height: 4),
                    Text(_steps[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: on ? FontWeight.w700 : FontWeight.w400,
                            color: on ? const Color(0xFF22D3EE) : null)),
                  ]),
            ),
          );
        },
      ),
    );
  }

  Widget _needData(Color muted) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              'Para ver esta etapa, preencha em "Poço e teste": profundidade, NE, ND (maior que NE), vazão do teste, vazão solicitada e horas/dia.',
              style: TextStyle(color: muted, fontSize: 13, height: 1.4)),
          const SizedBox(height: 14),
          PrimaryButton('Ir para "Poço e teste"', () => _go(1)),
        ]),
      );

  // ---- conteúdo de cada etapa ----
  List<Widget> _stepContent(Analysis? a, Color muted) {
    switch (_step) {
      case 0:
        return [
          _one(_f('name', 'Nome do poço', number: false)),
          _one(_f('location', 'Localização',
              number: false, icon: Icons.place_outlined)),
          _row(
              _f('population', 'População / unidades'),
              _drop('Finalidade do uso', _draft.use, _uses,
                  (v) => _draft.data['use'] = v)),
          const SectionLabel('Coordenadas (opcional)'),
          _one(DmsField(
              label: 'Latitude',
              isLat: true,
              value: _lat,
              onChanged: (v) => _lat = v)),
          _one(DmsField(
              label: 'Longitude',
              isLat: false,
              value: _lon,
              onChanged: (v) => _lon = v)),
          if (widget.original != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                label: const Text('Excluir este poço',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ),
        ];
      case 1:
        return [
          _row(_f('depth', 'Profundidade (m)'),
              _f('drillDiam', 'Diâm. perfuração (pol)')),
          _row(_f('casingDiam', 'Diâm. revestimento (pol)'),
              _f('pumpTime', 'Tempo de bombeamento (h)')),
          _row(_f('ne', 'Nível estático — NE (m)'),
              _f('nd', 'Nível dinâmico — ND (m)')),
          _one(_drop('Tipo de teste de bombeamento', _draft.testType,
              _testTypes, (v) => _draft.data['testType'] = v)),
          _row(_f('testFlow', 'Vazão do teste (m³/h)'),
              _f('reqFlow', 'Vazão solicitada (m³/h)')),
          _one(_f('hoursDay', 'Horas de bombeamento/dia')),
        ];
      case 2:
        return [
          _row(_f('pumpHeight', 'Altura da bomba (m)'),
              _f('crivo', 'Crivo — prof. da tela (m)')),
          const SectionLabel('Motor'),
          _row(_f('motorMarca', 'Motor — marca', number: false),
              _f('motorHP', 'Motor — HP')),
          _row(_f('motorModelo', 'Motor — modelo', number: false),
              _f('motorTensao', 'Motor — tensão', number: false)),
          _one(_f('motorTipo', 'Motor — tipo (TRI, MONO)', number: false)),
          const SectionLabel('Bomba'),
          _row(_f('bombaModelo', 'Bomba — modelo', number: false),
              _f('bombaEstagios', 'Bomba — estágios')),
        ];
      case 3:
        return [
          LayersEditor(
            initial: _draft.layers,
            depth: _draft.depth,
            onChanged: (l) => _draft.layers = l,
          ),
        ];
      case 4:
        if (a == null) return [_needData(muted)];
        return [
          StatGrid([
            StatCard('REBAIXAMENTO (s)', '${fmt(a.s)} m', sub: 'ND − NE'),
            StatCard('VAZÃO ESPECÍFICA', fmt(a.ve, 3), sub: 'm³/h/m'),
            StatCard('VOLUME DIÁRIO', '${fmt(a.volDaily, 1)} m³/dia',
                sub: 'Q × horas'),
            StatCard('VOLUME MENSAL', '${fmt(a.volMonth, 0)} m³',
                sub: '× 30 dias'),
            StatCard('VOLUME ANUAL', '${fmt(a.volYear, 0)} m³',
                sub: '× 365 dias'),
            StatCard('TESTADA × SOLICITADA', '${fmt(a.ratio)}×',
                sub:
                    '${fmt(_draft.testFlow, 1)} vs ${fmt(_draft.reqFlow, 1)} m³/h'),
          ]),
          const SizedBox(height: 10),
          StatusBadge(
              ok: a.sufficient,
              yes: 'Vazão testada suficiente',
              no: 'Vazão testada insuficiente'),
          const SectionLabel('Sustentabilidade do poço'),
          StatGrid([
            StatCard("COLUNA D'ÁGUA (CA)", '${fmt(a.ca, 1)} m', sub: 'P − NE'),
            StatCard('ND COM VAZÃO REQUERIDA', '${fmt(a.ndPrime)} m',
                sub: '(VR/VE) + NE'),
            StatCard("PERMANÊNCIA D'ÁGUA (PA)", '${fmt(a.pa, 1)} %',
                sub: "(P − ND') / CA"),
            StatCard('VAZÃO MÁX. SUSTENTÁVEL (VM)', '${fmt(a.vm, 1)} m³/h',
                sub: 'margem de 30%'),
          ]),
          const SizedBox(height: 10),
          StatusBadge(
              ok: a.sustainable, yes: 'SUSTENTÁVEL', no: 'NÃO SUSTENTÁVEL'),
          const ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Ver memória de cálculo',
                style: TextStyle(fontSize: 12.5)),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    "VE = VT / (ND − NE)\nND' = (VR / VE) + NE\nCA = P − NE\nPA = (P − ND') / CA × 100\nVM = [P − (CA × 0,3) − NE] × VE",
                    style: TextStyle(fontSize: 11, height: 1.7)),
              ),
              SizedBox(height: 12),
            ],
          ),
        ];
      default:
        if (a == null) return [_needData(muted)];
        // a chave reinicia o slider quando a vazão do teste muda
        return [
          ProfileAndSimulation(
              key: ValueKey(_draft.testFlow), poco: _draft, analysis: a),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final muted = Palette.of(context).muted;
    final a = _draft.hasData
        ? analyze(
            depth: _draft.depth!,
            ne: _draft.ne!,
            nd: _draft.nd!,
            testFlow: _draft.testFlow!,
            reqFlow: _draft.reqFlow!,
            hoursDay: _draft.hoursDay!)
        : null;
    final last = _step == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.original == null ? 'Novo cálculo V2' : 'Editar cálculo'),
        actions: [
          TextButton(
              onPressed: _save,
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF22D3EE)),
              child: const Text('Salvar')),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            if (_step > 0) ...[
              Expanded(
                child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: const Color(0xFF22D3EE),
                        side: const BorderSide(color: Color(0x6622D3EE))),
                    onPressed: () => _go(_step - 1),
                    child: const Text('← Voltar')),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: last
                  ? PrimaryButton('Salvar', _save)
                  : PrimaryButton(
                      _step == _steps.length - 2
                          ? 'Ver simulação →'
                          : 'Avançar →',
                      () => _go(_step + 1)),
            ),
          ]),
        ),
      ),
      body: Column(children: [
        _stepper(),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            children: [
              Text('${_step + 1}. ${_steps[_step]}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              ..._stepContent(a, muted),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ]),
    );
  }
}
