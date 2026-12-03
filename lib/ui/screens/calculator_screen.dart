// lib/ui/screens/calculator_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../domain/hydro_calc.dart';
import '../widgets/common.dart';
import 'coordinate_page.dart';

typedef CalcRow = (String label, String value);

class CalcSpec {
  const CalcSpec(
      this.title, this.subtitle, this.icon, this.inputs, this.compute);
  final String title, subtitle;
  final IconData icon;
  final List<String> inputs;
  final List<CalcRow> Function(List<double> v) compute;
}

final calcSpecs = <CalcSpec>[
  CalcSpec(
      'Rebaixamento',
      's = ND − NE',
      Icons.trending_down,
      ['Nível estático — NE (m)', 'Nível dinâmico — ND (m)'],
      (v) => [('Rebaixamento (s)', '${fmt(v[1] - v[0])} m')]),
  CalcSpec('Vazão específica', 'VE = VT / s', Icons.water_drop, [
    'Vazão de teste — VT (m³/h)',
    'Nível estático — NE (m)',
    'Nível dinâmico — ND (m)'
  ], (v) {
    final s = v[2] - v[1];
    return [
      ('Rebaixamento (s)', '${fmt(s)} m'),
      ('Vazão específica (VE)', s > 0 ? '${fmt(v[0] / s, 3)} m³/h/m' : '—')
    ];
  }),
  CalcSpec('Volumes de água', 'Diário, mensal e anual', Icons.opacity,
      ['Vazão (m³/h)', 'Horas de bombeamento/dia'], (v) {
    final d = v[0] * v[1];
    return [
      ('Volume diário', '${fmt(d, 1)} m³'),
      ('Volume mensal', '${fmt(d * 30, 0)} m³'),
      ('Volume anual', '${fmt(d * 365, 0)} m³')
    ];
  }),
  CalcSpec('Sustentabilidade', "CA, ND', PA, VM", Icons.balance, [
    'Profundidade — P (m)',
    'NE (m)',
    'ND (m)',
    'VT (m³/h)',
    'VR (m³/h)'
  ], (v) {
    final a = analyze(
        depth: v[0],
        ne: v[1],
        nd: v[2],
        testFlow: v[3],
        reqFlow: v[4],
        hoursDay: 0);
    if (a == null)
      return [('Resultado', 'Dados inválidos (ND deve ser maior que NE)')];
    return [
      ("Coluna d'água (CA)", '${fmt(a.ca, 1)} m'),
      ("ND'", '${fmt(a.ndPrime)} m'),
      ("Permanência d'água (PA)", '${fmt(a.pa, 1)} %'),
      ('Vazão máx. sustentável (VM)', '${fmt(a.vm, 1)} m³/h'),
      ('Situação', a.sustainable ? 'SUSTENTÁVEL' : 'NÃO SUSTENTÁVEL'),
    ];
  }),
  CalcSpec('Transmissividade', 'Cooper-Jacob: T = 0,183·Q/Δs', Icons.waves,
      ['Vazão — Q (m³/h)', 'Δs por ciclo log (m)'], (v) {
    final t = transmissivity(v[0], v[1]);
    return [('Transmissividade (T)', t == null ? '—' : '${fmt(t)} m²/h')];
  }),
];

class CalculatorHub extends StatelessWidget {
  const CalculatorHub({super.key, this.onHome});

  /// Se informado, mostra a seta de voltar e chama isto (ex.: ir à aba Início).
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    void go(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    Widget tile(IconData icon, String t, String s, Widget page) => Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => go(page),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: Colors.white, size: 22),
                    ),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(s,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11.5, color: p.muted, height: 1.3)),
                        ]),
                  ]),
            ),
          ),
        );

    Widget label(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
          child: Text(t.toUpperCase(),
              style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: .9,
                  fontWeight: FontWeight.w800,
                  color: AppColors.cyan)),
        );

    return Scaffold(
      appBar: AppBar(
        leading: onHome == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Voltar ao início',
                onPressed: onHome),
        title: const Text('Calculadora'),
      ),
      body: LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth >= 700 ? 3 : 2;
        const gap = 12.0;
        final total = math.min(c.maxWidth, 900.0) - 32;
        final w = (total - gap * (cols - 1)) / cols;
        Widget grid(List<Widget> items) => Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final i in items) SizedBox(width: w, height: 128, child: i)
              ],
            );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              // destaque: calculadora comum
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => go(const BasicCalculatorPage()),
                child: Ink(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(18)),
                  child: Stack(clipBehavior: Clip.hardEdge, children: [
                    // ícone grande e discreto ao fundo
                    Positioned(
                      right: 40,
                      bottom: -30,
                      child: Icon(Icons.calculate_rounded,
                          size: 120, color: Colors.white.withAlpha(30)),
                    ),
                    Row(children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(48),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withAlpha(90)),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 4))
                          ],
                        ),
                        child: const Icon(Icons.calculate_rounded,
                            color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Calculadora simples',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17)),
                              const SizedBox(height: 8),
                              Row(children: [
                                for (final s in const ['+', '−', '×', '÷', '%'])
                                  Container(
                                    width: 26,
                                    height: 26,
                                    margin: const EdgeInsets.only(right: 6),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(38),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: Colors.white.withAlpha(80)),
                                    ),
                                    child: Text(s,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                            height: 1)),
                                  ),
                              ]),
                            ]),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white),
                    ]),
                  ]),
                ),
              ),
              label('Hidrogeologia'),
              grid([
                for (final s in calcSpecs)
                  tile(s.icon, s.title, s.subtitle, CalculatorPage(spec: s)),
              ]),
              label('Conversores'),
              grid([
                tile(Icons.swap_horiz, 'Conversor de vazão',
                    'L/s, m³/h, m³/dia, m³/mês', const ConverterPage()),
                tile(
                    Icons.public,
                    'Conversor de coordenadas',
                    'Decimal, graus/min/seg, UTM e MGRS',
                    const CoordinatePage()),
              ]),
            ]),
          ),
        );
      }),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.spec});
  final CalcSpec spec;
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final List<TextEditingController> _c = [
    for (final _ in widget.spec.inputs) TextEditingController()
  ];
  List<CalcRow>? _rows;
  String? _error;

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    final v = [
      for (final c in _c) double.tryParse(c.text.trim().replaceAll(',', '.'))
    ];
    if (v.any((x) => x == null)) {
      setState(() {
        _rows = null;
        _error = 'Preencha todos os campos.';
      });
      return;
    }
    setState(() {
      _error = null;
      _rows = widget.spec.compute(v.cast<double>());
    });
  }

  void _limpar() {
    for (final c in _c) {
      c.clear();
    }
    setState(() {
      _rows = null;
      _error = null;
    });
  }

  Future<void> _copiar() async {
    final msg = ScaffoldMessenger.of(context);
    final txt = [
      widget.spec.title,
      for (final (l, v) in _rows!) '$l: $v',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: txt));
    msg.showSnackBar(const SnackBar(content: Text('Resultado copiado.')));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    CalcRow? hero;
    List<CalcRow> resto = const [];
    if (_rows != null && _rows!.isNotEmpty) {
      final i = _rows!.indexWhere((r) => r.$1 == 'Situação');
      final h = i >= 0 ? i : 0;
      hero = _rows![h];
      resto = [
        for (var k = 0; k < _rows!.length; k++)
          if (k != h) _rows![k]
      ];
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.spec.title),
        actions: [
          if (_rows != null)
            IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Copiar resultado',
                onPressed: _copiar),
          IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Limpar',
              onPressed: _limpar),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: PrimaryButton('Calcular', _calculate)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0x1422D3EE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x4422D3EE))),
              child: Row(children: [
                const Icon(Icons.functions, color: AppColors.cyan, size: 18),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(widget.spec.subtitle,
                        style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            color: AppColors.cyan))),
              ]),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _c.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: IconField(
                    controller: _c[i],
                    label: widget.spec.inputs[i],
                    number: true,
                    onChanged: (_) => setState(() => _rows = null)),
              ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            if (hero != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hero.$1.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              letterSpacing: .8,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      SelectableText(hero.$2,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800)),
                    ]),
              ),
              if (resto.isNotEmpty) ...[
                const SizedBox(height: 12),
                StatGrid(
                    [for (final (l, v) in resto) StatCard(l.toUpperCase(), v)]),
              ],
              const SizedBox(height: 8),
              Text(
                  'Resultado orientativo; confira com o método e a norma aplicáveis.',
                  style: TextStyle(fontSize: 11.5, color: p.muted)),
            ],
          ]),
        ),
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});
  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _value = TextEditingController();
  FlowUnit _unit = FlowUnit.m3h;
  Map<FlowUnit, double>? _result;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Conversor de vazão')),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: PrimaryButton('Calcular', () {
              final v =
                  double.tryParse(_value.text.trim().replaceAll(',', '.'));
              setState(
                  () => _result = v == null ? null : convertFlow(v, _unit));
            }),
          ),
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          IconField(
              controller: _value,
              label: 'Valor',
              number: true,
              onChanged: (_) => setState(() => _result = null)),
          const SizedBox(height: 12),
          DropdownButtonFormField<FlowUnit>(
            value: _unit,
            decoration: const InputDecoration(labelText: 'Unidade'),
            items: [
              for (final u in FlowUnit.values)
                DropdownMenuItem(value: u, child: Text(u.label))
            ],
            onChanged: (u) => setState(() {
              _unit = u ?? _unit;
              _result = null;
            }),
          ),
          const SizedBox(height: 18),
          if (_result != null)
            StatGrid([
              for (final e in _result!.entries)
                StatCard(
                    e.key.label.toUpperCase(),
                    fmt(e.value,
                        e.key == FlowUnit.ls || e.key == FlowUnit.m3h ? 3 : 1)),
            ]),
        ]),
      );
}

// ===================== Calculadora comum =====================
class BasicCalculatorPage extends StatefulWidget {
  const BasicCalculatorPage({super.key});
  @override
  State<BasicCalculatorPage> createState() => _BasicCalculatorPageState();
}

class _BasicCalculatorPageState extends State<BasicCalculatorPage> {
  String _display = '0';
  double? _acc;
  String? _op;
  bool _fresh = true; // próximo dígito começa um número novo
  final _history = <String>[];

  double get _val => double.tryParse(_display.replaceAll(',', '.')) ?? 0;

  String _f(double v) {
    if (v.isNaN || v.isInfinite) return 'Erro';
    if (v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
    var s = v.toStringAsFixed(8);
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    return s.replaceAll('.', ',');
  }

  double? _calc(double a, String op, double b) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? null : a / b;
    }
    return b;
  }

  void _digit(String d) => setState(() {
        if (_display == 'Erro') _clear();
        if (_fresh) {
          _display = d;
          _fresh = false;
        } else if (_display.replaceAll(RegExp(r'[-,]'), '').length < 15) {
          _display = _display == '0' ? d : _display + d;
        }
      });

  void _dot() => setState(() {
        if (_display == 'Erro') _clear();
        if (_fresh) {
          _display = '0,';
          _fresh = false;
        } else if (!_display.contains(',')) {
          _display += ',';
        }
      });

  void _setOp(String op) => setState(() {
        if (_display == 'Erro') return;
        if (_op != null && !_fresh) {
          final r = _calc(_acc!, _op!, _val);
          if (r == null) {
            _display = 'Erro';
            _acc = null;
            _op = null;
            _fresh = true;
            return;
          }
          _acc = r;
          _display = _f(r);
        } else {
          _acc = _val;
        }
        _op = op;
        _fresh = true;
      });

  void _equals() => setState(() {
        if (_op == null || _acc == null) return;
        final b = _val;
        final r = _calc(_acc!, _op!, b);
        if (r == null) {
          _display = 'Erro';
        } else {
          _history.insert(0, '${_f(_acc!)} $_op ${_f(b)} = ${_f(r)}');
          if (_history.length > 30) _history.removeLast();
          _display = _f(r);
        }
        _acc = null;
        _op = null;
        _fresh = true;
      });

  void _percent() => setState(() {
        if (_display == 'Erro') return;
        final v =
            (_acc != null && _op != null) ? _acc! * _val / 100 : _val / 100;
        _display = _f(v);
        _fresh = true;
      });

  void _neg() => setState(() {
        if (_display == 'Erro' || _display == '0') return;
        _display =
            _display.startsWith('-') ? _display.substring(1) : '-$_display';
      });

  void _back() => setState(() {
        if (_fresh || _display == 'Erro') return;
        _display = _display.length <= 1
            ? '0'
            : _display.substring(0, _display.length - 1);
        if (_display == '-' || _display.isEmpty) _display = '0';
      });

  void _clear() {
    _display = '0';
    _acc = null;
    _op = null;
    _fresh = true;
  }

  KeyEventResult _key(FocusNode n, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter) {
      _equals();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.backspace) {
      _back();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape) {
      setState(_clear);
      return KeyEventResult.handled;
    }
    final c = e.character;
    if (c == null) return KeyEventResult.ignored;
    if (RegExp(r'^[0-9]$').hasMatch(c)) {
      _digit(c);
    } else if (c == ',' || c == '.') {
      _dot();
    } else if (c == '+') {
      _setOp('+');
    } else if (c == '-') {
      _setOp('−');
    } else if (c == '*' || c == 'x' || c == 'X') {
      _setOp('×');
    } else if (c == '/') {
      _setOp('÷');
    } else if (c == '=') {
      _equals();
    } else if (c == '%') {
      _percent();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Future<void> _copy() async {
    final msg = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _display));
    msg.showSnackBar(const SnackBar(content: Text('Resultado copiado.')));
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).hintColor;
    final expr = _op != null && _acc != null ? '${_f(_acc!)} $_op' : '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora simples'),
        actions: [
          IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copiar resultado',
              onPressed: _copy),
          if (_history.isNotEmpty)
            IconButton(
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Limpar histórico',
                onPressed: () => setState(_history.clear)),
        ],
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: _key,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(children: [
                Expanded(
                  child: ListView(
                    reverse: true,
                    children: [
                      for (final h in _history.take(6).toList().reversed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(h,
                              textAlign: TextAlign.right,
                              style: TextStyle(color: muted, fontSize: 13)),
                        ),
                    ].reversed.toList(),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(expr,
                      style:
                          TextStyle(color: muted, fontSize: 16, height: 1.6)),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_display,
                        maxLines: 1,
                        style: const TextStyle(
                            fontSize: 52, fontWeight: FontWeight.w300)),
                  ),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25,
                  children: [
                    _k('C', () => setState(_clear), kind: _K.fn),
                    _k('⌫', _back, kind: _K.fn),
                    _k('%', _percent, kind: _K.fn),
                    _k('÷', () => _setOp('÷'), kind: _K.op),
                    _k('7', () => _digit('7')),
                    _k('8', () => _digit('8')),
                    _k('9', () => _digit('9')),
                    _k('×', () => _setOp('×'), kind: _K.op),
                    _k('4', () => _digit('4')),
                    _k('5', () => _digit('5')),
                    _k('6', () => _digit('6')),
                    _k('−', () => _setOp('−'), kind: _K.op),
                    _k('1', () => _digit('1')),
                    _k('2', () => _digit('2')),
                    _k('3', () => _digit('3')),
                    _k('+', () => _setOp('+'), kind: _K.op),
                    _k('±', _neg, kind: _K.fn),
                    _k('0', () => _digit('0')),
                    _k(',', _dot),
                    _k('=', _equals, kind: _K.eq),
                  ],
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _k(String t, VoidCallback onTap, {_K kind = _K.num}) {
    final card = Theme.of(context).cardColor;
    Color? bg = card;
    Gradient? g;
    Color fg = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;
    switch (kind) {
      case _K.eq:
        g = AppColors.gradient;
        bg = null;
        fg = Colors.white;
        break;
      case _K.op:
        bg = const Color(0x2222D3EE);
        fg = AppColors.cyan;
        break;
      case _K.fn:
        fg = AppColors.cyan;
        break;
      case _K.num:
        break;
    }
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
            color: bg, gradient: g, borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Center(
            child: Text(t,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight:
                        kind == _K.num ? FontWeight.w500 : FontWeight.w700,
                    color: fg)),
          ),
        ),
      ),
    );
  }
}

enum _K { num, fn, op, eq }
