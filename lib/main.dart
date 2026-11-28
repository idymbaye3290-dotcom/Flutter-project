import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculatrice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.orange,
      ),
      home: const CalculatorPage(),
    );
  }
}

enum BtnKind { digit, operator, action, equals }

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expr = '';
  double? _acc;
  String? _op;
  bool _fresh = true;

  double get _value => double.tryParse(_display) ?? 0;

  String _fmt(double v) {
    if (v.isNaN || v.isInfinite) return 'Erreur';
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    String s = v.toStringAsPrecision(12);
    if (s.contains('e')) return s;
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      s = s.replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  double? _apply(double a, String op, double b) {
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

  void _error() {
    _display = 'Erreur';
    _expr = '';
    _acc = null;
    _op = null;
    _fresh = true;
  }

  void _digit(String d) {
    setState(() {
      if (_fresh) {
        _display = d;
        _fresh = false;
      } else if (_display == '0') {
        _display = d;
      } else if (_display.length < 15) {
        _display += d;
      }
    });
  }

  void _dot() {
    setState(() {
      if (_fresh) {
        _display = '0.';
        _fresh = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _operator(String o) {
    setState(() {
      if (_acc != null && _op != null && !_fresh) {
        final r = _apply(_acc!, _op!, _value);
        if (r == null) {
          _error();
          return;
        }
        _acc = r;
        _display = _fmt(r);
      } else if (_acc == null) {
        _acc = _value;
      }
      _op = o;
      _fresh = true;
      _expr = '${_fmt(_acc!)} $o';
    });
  }

  void _equals() {
    if (_acc == null || _op == null) return;
    setState(() {
      final b = _value;
      final r = _apply(_acc!, _op!, b);
      if (r == null) {
        _error();
        return;
      }
      _expr = '${_fmt(_acc!)} $_op ${_fmt(b)} =';
      _display = _fmt(r);
      _acc = null;
      _op = null;
      _fresh = true;
    });
  }

  void _percent() {
    setState(() {
      _display = _fmt(_value / 100);
      _fresh = true;
    });
  }

  void _negate() {
    setState(() {
      if (_display == '0' || _display == 'Erreur') return;
      _display =
          _display.startsWith('-') ? _display.substring(1) : '-$_display';
    });
  }

  void _backspace() {
    setState(() {
      if (_fresh) return;
      if (_display.length > 1 &&
          !(_display.length == 2 && _display.startsWith('-'))) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
        _fresh = true;
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _expr = '';
      _acc = null;
      _op = null;
      _fresh = true;
    });
  }

  Widget _btn(String label, VoidCallback onTap, BtnKind kind) {
    Color bg;
    Color fg = Colors.white;
    switch (kind) {
      case BtnKind.digit:
        bg = const Color(0xFF2B2B2B);
        break;
      case BtnKind.action:
        bg = const Color(0xFF4A4A4A);
        break;
      case BtnKind.operator:
        bg = const Color(0xFFFF9500);
        break;
      case BtnKind.equals:
        bg = const Color(0xFFFF9500);
        break;
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: bg,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 28, color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) => Row(children: children);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _expr,
                        style: const TextStyle(
                            fontSize: 22, color: Colors.white54),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _display,
                          maxLines: 1,
                          style: const TextStyle(
                              fontSize: 72, fontWeight: FontWeight.w300),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _row([
                _btn('C', _clear, BtnKind.action),
                _btn('⌫', _backspace, BtnKind.action),
                _btn('%', _percent, BtnKind.action),
                _btn('÷', () => _operator('÷'), BtnKind.operator),
              ]),
              _row([
                _btn('7', () => _digit('7'), BtnKind.digit),
                _btn('8', () => _digit('8'), BtnKind.digit),
                _btn('9', () => _digit('9'), BtnKind.digit),
                _btn('×', () => _operator('×'), BtnKind.operator),
              ]),
              _row([
                _btn('4', () => _digit('4'), BtnKind.digit),
                _btn('5', () => _digit('5'), BtnKind.digit),
                _btn('6', () => _digit('6'), BtnKind.digit),
                _btn('−', () => _operator('−'), BtnKind.operator),
              ]),
              _row([
                _btn('1', () => _digit('1'), BtnKind.digit),
                _btn('2', () => _digit('2'), BtnKind.digit),
                _btn('3', () => _digit('3'), BtnKind.digit),
                _btn('+', () => _operator('+'), BtnKind.operator),
              ]),
              _row([
                _btn('±', _negate, BtnKind.digit),
                _btn('0', () => _digit('0'), BtnKind.digit),
                _btn('.', _dot, BtnKind.digit),
                _btn('=', _equals, BtnKind.equals),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
