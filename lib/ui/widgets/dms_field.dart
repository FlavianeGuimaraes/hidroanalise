// lib/ui/widgets/dms_field.dart
// Coordenada em graus, minutos e segundos (aceita vírgula).
// Recebe e entrega o valor em graus decimais (com sinal).
import 'package:flutter/material.dart';

class DmsField extends StatefulWidget {
  const DmsField({
    super.key,
    required this.label,
    required this.isLat,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool isLat;
  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  State<DmsField> createState() => _DmsFieldState();
}

class _DmsFieldState extends State<DmsField> {
  final _g = TextEditingController();
  final _m = TextEditingController();
  final _s = TextEditingController();
  late String _hem = widget.isLat ? 'S' : 'W';

  @override
  void initState() {
    super.initState();
    final v = widget.value;
    if (v == null) return;
    _hem = widget.isLat ? (v < 0 ? 'S' : 'N') : (v < 0 ? 'W' : 'E');
    final tot = (v.abs() * 360000).round() / 100; // segundos totais
    final g = (tot / 3600).floor();
    final m = ((tot - g * 3600) / 60).floor();
    final s = tot - g * 3600 - m * 60;
    _g.text = '$g';
    _m.text = '$m';
    _s.text = s.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  void dispose() {
    _g.dispose();
    _m.dispose();
    _s.dispose();
    super.dispose();
  }

  double? _n(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _emit() {
    final g = _n(_g);
    if (g == null) {
      widget.onChanged(null);
    } else {
      final d = g + (_n(_m) ?? 0) / 60 + (_n(_s) ?? 0) / 3600;
      widget.onChanged((_hem == 'S' || _hem == 'W') ? -d : d);
    }
    setState(() {});
  }

  Widget _box(TextEditingController c, String l, String suf, int flex) =>
      Expanded(
        flex: flex,
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => _emit(),
          decoration: InputDecoration(labelText: l, suffixText: suf),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final g = _n(_g);
    final m = _n(_m) ?? 0;
    final s = _n(_s) ?? 0;
    final lim = widget.isLat ? 90 : 180;
    String? erro;
    if (g != null && g > lim) erro = 'Grau deve ser até $lim';
    if (m >= 60 || s >= 60)
      erro = 'Minutos e segundos devem ser menores que 60';
    final opts = widget.isLat ? ['N', 'S'] : ['E', 'W'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Row(children: [
        _box(_g, 'Grau', '°', 3),
        const SizedBox(width: 8),
        _box(_m, 'Min', "'", 3),
        const SizedBox(width: 8),
        _box(_s, 'Seg', '"', 4),
        const SizedBox(width: 8),
        SizedBox(
          width: 64,
          child: DropdownButtonFormField<String>(
            value: _hem,
            decoration: const InputDecoration(labelText: ' '),
            items: [
              for (final o in opts) DropdownMenuItem(value: o, child: Text(o))
            ],
            onChanged: (v) {
              _hem = v ?? _hem;
              _emit();
            },
          ),
        ),
      ]),
      if (erro != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(erro,
              style: const TextStyle(color: Colors.orange, fontSize: 12)),
        ),
    ]);
  }
}
