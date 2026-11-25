// lib/ui/widgets/layers_editor.dart
import 'package:flutter/material.dart';
import '../../domain/camadas.dart';

/// Editor das camadas litológicas do poço (de cima para baixo).
class LayersEditor extends StatefulWidget {
  const LayersEditor({
    super.key,
    required this.initial,
    required this.depth,
    required this.onChanged,
  });

  final List<Camada> initial;
  final double? depth;
  final ValueChanged<List<Camada>> onChanged;

  @override
  State<LayersEditor> createState() => _LayersEditorState();
}

class _Row {
  _Row(this.id, Camada c)
      : tipo = c.tipo,
        nome = TextEditingController(text: c.nome),
        de = TextEditingController(text: _fmt(c.de)),
        ate = TextEditingController(text: _fmt(c.ate));
  final int id;
  String tipo;
  final TextEditingController nome, de, ate;
  final FocusNode foco = FocusNode();

  static String _fmt(double? v) => v == null
      ? ''
      : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  static double? _num(String t) =>
      double.tryParse(t.trim().replaceAll(',', '.'));

  Camada toCamada() => Camada(
      tipo: tipo,
      nome: nome.text.trim(),
      de: _num(de.text),
      ate: _num(ate.text));

  void dispose() {
    foco.dispose();
    nome.dispose();
    de.dispose();
    ate.dispose();
  }
}

class _LayersEditorState extends State<LayersEditor> {
  final _rows = <_Row>[];
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    for (final c in widget.initial) {
      _rows.add(_Row(_nextId++, c));
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  List<Camada> get _camadas => _rows.map((r) => r.toCamada()).toList();

  void _changed() {
    widget.onChanged(_camadas);
    setState(() {});
  }

  void _add() {
    final last = _camadas.isNotEmpty ? _camadas.last.ate : null;
    _rows.add(_Row(_nextId++, Camada(de: last ?? 0)));
    _changed();
  }

  void _example() {
    final d = (widget.depth ?? 100).toDouble();
    String f(double v) => v.toStringAsFixed(1);
    final cuts = [0.0, d * .08, d * .24, d * .5, d];
    final tipos = [
      'Solo / aterro',
      'Argila',
      'Saprolito (rocha alterada)',
      'Rocha fraturada / cristalina'
    ];
    for (final r in _rows) {
      r.dispose();
    }
    _rows
      ..clear()
      ..addAll([
        for (var i = 0; i < 4; i++)
          _Row(
              _nextId++,
              Camada(
                  tipo: tipos[i],
                  nome: litNomes[tipos[i]]!.first,
                  de: double.parse(f(cuts[i])),
                  ate: double.parse(f(cuts[i + 1]))))
      ]);
    _changed();
  }

  void _clear() {
    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final avisos = camadasAvisos(_camadas, widget.depth);
    final muted = Theme.of(context).hintColor;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
          'Informe as camadas do perfil geológico deste poço, de cima para baixo. '
          'Sem camadas, o perfil mostra um exemplo ilustrativo.',
          style: TextStyle(color: muted, fontSize: 12.5, height: 1.4)),
      const SizedBox(height: 4),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: const Text('💡 Como nomear as camadas',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        children: const [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
                '• O tipo define o desenho; o nome é livre — escolha uma sugestão ao digitar ou escreva o seu.\n'
                '• Copie do perfil litológico do SIAGAS ou do relatório de perfuração.\n'
                '• Padrão: material + granulometria/aspecto (ex.: "Arenito fino friável").\n'
                '• Se souber, acrescente a formação (ex.: "Arenito — Fm. Itapecuru").\n'
                '• As camadas mudam de ponto a ponto: não reaproveite o perfil de outro poço sem conferir.\n'
                '• Preencha De–Até sem lacunas.',
                style: TextStyle(fontSize: 12, height: 1.6)),
          ),
          SizedBox(height: 8),
        ],
      ),
      for (var i = 0; i < _rows.length; i++) _rowCard(i),
      if (avisos.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(avisos.map((a) => '⚠ $a').join('\n'),
              style: const TextStyle(
                  color: Colors.orange, fontSize: 12, height: 1.5)),
        ),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar camada')),
        OutlinedButton(onPressed: _example, child: const Text('Usar exemplo')),
        if (_rows.isNotEmpty)
          TextButton(onPressed: _clear, child: const Text('Limpar')),
      ]),
    ]);
  }

  Widget _rowCard(int i) {
    final r = _rows[i];
    final nomes = [...(litNomes[r.tipo] ?? const <String>[]), ...formacoes];
    return Card(
      key: ValueKey(r.id),
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: litTipos.contains(r.tipo) ? r.tipo : litTipos.last,
                isExpanded: true,
                decoration:
                    InputDecoration(labelText: 'Camada ${i + 1} — tipo'),
                items: [
                  for (final t in litTipos)
                    DropdownMenuItem(
                        value: t,
                        child: Text(t, overflow: TextOverflow.ellipsis))
                ],
                onChanged: (v) {
                  r.tipo = v ?? r.tipo;
                  _changed();
                },
              ),
            ),
            IconButton(
              tooltip: 'Remover camada',
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                _rows.removeAt(i).dispose();
                _changed();
              },
            ),
          ]),
          const SizedBox(height: 10),
          RawAutocomplete<String>(
            textEditingController: r.nome,
            focusNode: r.foco,
            optionsBuilder: (v) {
              final q = v.text.toLowerCase();
              return nomes
                  .where((n) => q.isEmpty || n.toLowerCase().contains(q));
            },
            onSelected: (_) => _changed(),
            fieldViewBuilder: (ctx, ctrl, focus, _) => TextField(
              controller: ctrl,
              focusNode: focus,
              onChanged: (_) => _changed(),
              decoration: InputDecoration(
                  labelText: 'Nome da camada', hintText: 'Ex.: ${nomes.first}'),
            ),
            optionsViewBuilder: (ctx, onSelected, options) => Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxHeight: 220, maxWidth: 320),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: [
                      for (final o in options)
                        ListTile(
                            dense: true,
                            title: Text(o),
                            onTap: () => onSelected(o)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _num(r.de, 'De (m)')),
            const SizedBox(width: 12),
            Expanded(child: _num(r.ate, 'Até (m)')),
          ]),
        ]),
      ),
    );
  }

  Widget _num(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => _changed(),
        decoration: InputDecoration(labelText: label),
      );
}
