import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const GcApp());
}

class GcApp extends StatelessWidget {
  const GcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gc',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Avenir',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A9D8),
          brightness: Brightness.light,
        ),
      ),
      home: const GraphingCalculatorScreen(),
    );
  }
}

class GraphingCalculatorScreen extends StatefulWidget {
  const GraphingCalculatorScreen({super.key});

  @override
  State<GraphingCalculatorScreen> createState() =>
      _GraphingCalculatorScreenState();
}

class _GraphingCalculatorScreenState extends State<GraphingCalculatorScreen> {
  final TextEditingController _expressionController = TextEditingController(
    text: 'sin(x) + x^2 / 8',
  );
  GraphFunction? _function;
  String? _errorText;
  double _centerX = 0;
  double _centerY = 0;
  double _scale = 42;

  @override
  void initState() {
    super.initState();
    _compileExpression();
  }

  @override
  void dispose() {
    _expressionController.dispose();
    super.dispose();
  }

  void _compileExpression() {
    if (_expressionController.text.trim().isEmpty) {
      setState(() {
        _function = null;
        _errorText = null;
      });
      return;
    }

    try {
      final parser = ExpressionParser(_expressionController.text);
      final parsed = parser.parse();
      setState(() {
        _function = parsed;
        _errorText = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _function = null;
        _errorText = error.message;
      });
    }
  }

  void _zoom(double multiplier) {
    setState(() => _scale = (_scale * multiplier).clamp(18, 180));
  }

  void _resetView() {
    setState(() {
      _centerX = 0;
      _centerY = 0;
      _scale = 42;
    });
  }

  void _pan(DragUpdateDetails details) {
    setState(() {
      _centerX -= details.delta.dx / _scale;
      _centerY += details.delta.dy / _scale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Stack(
          children: [
            const _AeroBackdrop(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  if (!isWide) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _GraphPanel(
                              function: _function,
                              center: Offset(_centerX, _centerY),
                              scale: _scale,
                              onPan: _pan,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ControlPanel(
                            expressionController: _expressionController,
                            errorText: _errorText,
                            onExpressionChanged: _compileExpression,
                            onZoomIn: () => _zoom(1.22),
                            onZoomOut: () => _zoom(0.82),
                            onResetView: _resetView,
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 36,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1060),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _GraphPanel(
                                  function: _function,
                                  center: Offset(_centerX, _centerY),
                                  scale: _scale,
                                  onPan: _pan,
                                ),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 330,
                                child: _ControlPanel(
                                  expressionController: _expressionController,
                                  errorText: _errorText,
                                  onExpressionChanged: _compileExpression,
                                  onZoomIn: () => _zoom(1.22),
                                  onZoomOut: () => _zoom(0.82),
                                  onResetView: _resetView,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GraphPanel extends StatelessWidget {
  const _GraphPanel({
    required this.function,
    required this.center,
    required this.scale,
    required this.onPan,
  });

  final GraphFunction? function;
  final Offset center;
  final double scale;
  final ValueChanged<DragUpdateDetails> onPan;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final graphSize = Size(
            constraints.maxWidth,
            constraints.hasBoundedHeight
                ? constraints.maxHeight
                : constraints.maxWidth.clamp(320, 560) * 0.78,
          );
          return GestureDetector(
            onPanUpdate: onPan,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: graphSize.height,
                child: CustomPaint(
                  key: const ValueKey('graph-canvas'),
                  painter: _GraphPainter(
                    function: function,
                    center: center,
                    scale: scale,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ControlPanel extends StatelessWidget {
  const _ControlPanel({
    required this.expressionController,
    required this.errorText,
    required this.onExpressionChanged,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetView,
  });

  final TextEditingController expressionController;
  final String? errorText;
  final VoidCallback onExpressionChanged;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetView;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LabeledControl(
            label: 'y =',
            child: TextField(
              key: const ValueKey('expression-input'),
              controller: expressionController,
              onChanged: (_) => onExpressionChanged(),
              autocorrect: false,
              keyboardType: TextInputType.text,
              style: const TextStyle(
                color: Color(0xFF06324A),
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                hintText: 'Enter an equation.',
                hintStyle: TextStyle(
                  color: const Color(0xFF06324A).withValues(alpha: 0.22),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
                errorText: errorText,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.82),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                border: _fieldBorder(const Color(0x6689E9FF)),
                enabledBorder: _fieldBorder(const Color(0x6689E9FF)),
                focusedBorder: _fieldBorder(const Color(0xFF00A9D8)),
                errorBorder: _fieldBorder(const Color(0xFFDE4B6B)),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  onPressed: () {
                    expressionController.clear();
                    onExpressionChanged();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _IconPillButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove_rounded,
                  onPressed: onZoomOut,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IconPillButton(
                  tooltip: 'Reset view',
                  icon: Icons.filter_center_focus_rounded,
                  onPressed: onResetView,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IconPillButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add_rounded,
                  onPressed: onZoomIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _fieldBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color, width: 1.4),
    );
  }
}

class _IconPillButton extends StatelessWidget {
  const _IconPillButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.72),
        shape: const StadiumBorder(
          side: BorderSide(color: Color(0x6689E9FF), width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            height: 48,
            child: Icon(icon, color: const Color(0xFF06445E), size: 28),
          ),
        ),
      ),
    );
  }
}

class _LabeledControl extends StatelessWidget {
  const _LabeledControl({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 7),
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF06324A).withValues(alpha: 0.68),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.82),
            Colors.white.withValues(alpha: 0.48),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.72),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0076A6).withValues(alpha: 0.2),
            blurRadius: 36,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AeroBackdrop extends StatelessWidget {
  const _AeroBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF4A8),
            Color(0xFFC8F47A),
            Color(0xFF72DEA4),
            Color(0xFF7DE7FF),
            Color(0xFF4EB4F5),
          ],
          stops: [0, 0.24, 0.5, 0.76, 1],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

typedef GraphFunction = double Function(double x);

class _GraphPainter extends CustomPainter {
  _GraphPainter({
    required this.function,
    required this.center,
    required this.scale,
  });

  final GraphFunction? function;
  final Offset center;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF6FEFF), Color(0xFFDDF8FF), Color(0xFFEFFFD5)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    _drawGrid(canvas, size);
    _drawFunction(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF078EB9).withValues(alpha: 0.24)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = const Color(0xFF06445E).withValues(alpha: 0.76)
      ..strokeWidth = 2;

    final step = _gridStep();
    final startX = center.dx - size.width / (2 * scale);
    final endX = center.dx + size.width / (2 * scale);
    final startY = center.dy - size.height / (2 * scale);
    final endY = center.dy + size.height / (2 * scale);

    for (var x = (startX / step).floor() * step; x <= endX; x += step) {
      final screenX = _toScreen(Offset(x, 0), size).dx;
      canvas.drawLine(
        Offset(screenX, 0),
        Offset(screenX, size.height),
        gridPaint,
      );
    }

    for (var y = (startY / step).floor() * step; y <= endY; y += step) {
      final screenY = _toScreen(Offset(0, y), size).dy;
      canvas.drawLine(
        Offset(0, screenY),
        Offset(size.width, screenY),
        gridPaint,
      );
    }

    final axisX = _toScreen(Offset(0, 0), size).dx;
    final axisY = _toScreen(Offset(0, 0), size).dy;
    if (axisX >= 0 && axisX <= size.width) {
      canvas.drawLine(Offset(axisX, 0), Offset(axisX, size.height), axisPaint);
    }
    if (axisY >= 0 && axisY <= size.height) {
      canvas.drawLine(Offset(0, axisY), Offset(size.width, axisY), axisPaint);
    }
  }

  void _drawFunction(Canvas canvas, Size size) {
    if (function == null) return;

    final glowPaint = Paint()
      ..color = const Color(0xFF00A9D8).withValues(alpha: 0.2)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final linePaint = Paint()
      ..color = const Color(0xFF004A6A)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paths = _pathsFor(size);
    for (final path in paths) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);
    }
  }

  List<Path> _pathsFor(Size size) {
    final paths = <Path>[];
    var path = Path();
    var drawing = false;
    double? previousY;

    for (var px = 0.0; px <= size.width; px += 1) {
      final x = (px - size.width / 2) / scale + center.dx;
      final y = function!(x);
      final visible = y.isFinite && y.abs() < 1000000;

      if (!visible ||
          (previousY != null && (y - previousY).abs() * scale > size.height)) {
        if (drawing) paths.add(path);
        path = Path();
        drawing = false;
        previousY = visible ? y : null;
        continue;
      }

      final screen = _toScreen(Offset(x, y), size);
      if (drawing) {
        path.lineTo(screen.dx, screen.dy);
      } else {
        path.moveTo(screen.dx, screen.dy);
        drawing = true;
      }
      previousY = y;
    }

    if (drawing) paths.add(path);
    return paths;
  }

  double _gridStep() {
    const targets = [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0];
    for (final target in targets) {
      if (target * scale >= 28) return target;
    }
    return 20;
  }

  Offset _toScreen(Offset graph, Size size) {
    return Offset(
      size.width / 2 + (graph.dx - center.dx) * scale,
      size.height / 2 - (graph.dy - center.dy) * scale,
    );
  }

  @override
  bool shouldRepaint(_GraphPainter oldDelegate) {
    return function != oldDelegate.function ||
        center != oldDelegate.center ||
        scale != oldDelegate.scale;
  }
}

class ExpressionParser {
  ExpressionParser(String source) : source = _normalize(source);

  final String source;
  var _index = 0;

  static String _normalize(String source) {
    var text = source
        .trim()
        .replaceAll('π', 'pi')
        .replaceAll('×', '*')
        .replaceAll('÷', '/');
    final equalsIndex = text.indexOf('=');
    if (equalsIndex != -1) {
      final left = text.substring(0, equalsIndex).replaceAll(' ', '');
      if (left == 'y' || left == 'f(x)') {
        text = text.substring(equalsIndex + 1).trim();
      }
    }
    return text;
  }

  GraphFunction parse() {
    if (source.isEmpty) {
      throw const FormatException('Enter an equation.');
    }
    final expression = _parseExpression();
    _skipSpaces();
    if (!_isAtEnd) {
      throw FormatException('Unexpected "${source[_index]}".');
    }
    return expression;
  }

  GraphFunction _parseExpression() {
    var left = _parseTerm();
    while (true) {
      _skipSpaces();
      if (_match('+')) {
        final previous = left;
        final right = _parseTerm();
        left = (x) => previous(x) + right(x);
      } else if (_match('-')) {
        final previous = left;
        final right = _parseTerm();
        left = (x) => previous(x) - right(x);
      } else {
        return left;
      }
    }
  }

  GraphFunction _parseTerm() {
    var left = _parsePower();
    while (true) {
      _skipSpaces();
      if (_match('*')) {
        final previous = left;
        final right = _parsePower();
        left = (x) => previous(x) * right(x);
      } else if (_match('/')) {
        final previous = left;
        final right = _parsePower();
        left = (x) => previous(x) / right(x);
      } else if (_match('%')) {
        final previous = left;
        final right = _parsePower();
        left = (x) => previous(x) % right(x);
      } else if (_startsPrimary) {
        final previous = left;
        final right = _parsePower();
        left = (x) => previous(x) * right(x);
      } else {
        return left;
      }
    }
  }

  GraphFunction _parsePower() {
    var left = _parseUnary();
    _skipSpaces();
    if (_match('^')) {
      final previous = left;
      final right = _parsePower();
      left = (x) => math.pow(previous(x), right(x)).toDouble();
    }
    return left;
  }

  GraphFunction _parseUnary() {
    _skipSpaces();
    if (_match('+')) return _parseUnary();
    if (_match('-')) {
      final value = _parseUnary();
      return (x) => -value(x);
    }
    return _parsePrimary();
  }

  GraphFunction _parsePrimary() {
    _skipSpaces();
    GraphFunction value;
    if (_match('(')) {
      final expression = _parseExpression();
      _skipSpaces();
      if (!_match(')')) throw const FormatException('Missing closing ")".');
      value = expression;
    } else if (_peekIsDigit || _peek == '.') {
      value = _number();
    } else if (_peekIsLetter) {
      value = _identifier();
    } else {
      if (_isAtEnd) {
        throw const FormatException('Complete the equation.');
      }
      throw const FormatException('Enter an equation.');
    }

    while (true) {
      _skipSpaces();
      if (!_match('!')) return value;
      final previous = value;
      value = (x) => _factorial(previous(x));
    }
  }

  GraphFunction _number() {
    final start = _index;
    while (_peekIsDigit || _peek == '.') {
      _index++;
    }
    if ((_peek == 'e' || _peek == 'E') &&
        _index + 1 < source.length &&
        _nextStartsExponent) {
      _index++;
      if (_peek == '+' || _peek == '-') _index++;
      while (_peekIsDigit) {
        _index++;
      }
    }
    final text = source.substring(start, _index);
    final value = double.tryParse(text);
    if (value == null) throw FormatException('Invalid number "$text".');
    return (_) => value;
  }

  GraphFunction _identifier() {
    final start = _index;
    while (_peekIsIdentifierPart) {
      _index++;
    }
    final name = source.substring(start, _index).toLowerCase();
    if (name == 'x') return (x) => x;
    if (name == 'pi') return (_) => math.pi;
    if (name == 'e') return (_) => math.e;

    _skipSpaces();
    if (!_match('(')) {
      throw FormatException('Unknown value "$name"');
    }
    final arguments = <GraphFunction>[];
    _skipSpaces();
    if (!_match(')')) {
      while (true) {
        arguments.add(_parseExpression());
        _skipSpaces();
        if (_match(')')) break;
        if (!_match(',')) {
          throw const FormatException('Separate function arguments with ",".');
        }
      }
    }
    return _function(name, arguments);
  }

  GraphFunction _function(String name, List<GraphFunction> arguments) {
    GraphFunction oneArg(double Function(double value) function) {
      _expectArgumentCount(name, arguments, 1);
      final argument = arguments.first;
      return (x) => function(argument(x));
    }

    GraphFunction twoArgs(
      double Function(double first, double second) function,
    ) {
      _expectArgumentCount(name, arguments, 2);
      final first = arguments[0];
      final second = arguments[1];
      return (x) => function(first(x), second(x));
    }

    return switch (name) {
      'sin' => oneArg(math.sin),
      'cos' => oneArg(math.cos),
      'tan' => oneArg(math.tan),
      'asin' || 'arcsin' => oneArg(math.asin),
      'acos' || 'arccos' => oneArg(math.acos),
      'atan' || 'arctan' => oneArg(math.atan),
      'sinh' => oneArg((value) => (math.exp(value) - math.exp(-value)) / 2),
      'cosh' => oneArg((value) => (math.exp(value) + math.exp(-value)) / 2),
      'tanh' => oneArg((value) {
        final positive = math.exp(value);
        final negative = math.exp(-value);
        return (positive - negative) / (positive + negative);
      }),
      'sqrt' => oneArg(math.sqrt),
      'cbrt' => oneArg((value) => math.pow(value, 1 / 3).toDouble()),
      'abs' => oneArg((value) => value.abs()),
      'floor' => oneArg((value) => value.floorToDouble()),
      'ceil' || 'ceiling' => oneArg((value) => value.ceilToDouble()),
      'round' => oneArg((value) => value.roundToDouble()),
      'ln' => oneArg(math.log),
      'log' || 'log10' => oneArg((value) => math.log(value) / math.ln10),
      'exp' => oneArg(math.exp),
      'sec' => oneArg((value) => 1 / math.cos(value)),
      'csc' => oneArg((value) => 1 / math.sin(value)),
      'cot' => oneArg((value) => 1 / math.tan(value)),
      'sign' || 'sgn' => oneArg((value) => value.sign),
      'min' => twoArgs(math.min),
      'max' => twoArgs(math.max),
      'pow' => twoArgs((base, exponent) => math.pow(base, exponent).toDouble()),
      'root' => twoArgs(
        (degree, value) => math.pow(value, 1 / degree).toDouble(),
      ),
      _ => throw FormatException('Unknown function "$name".'),
    };
  }

  void _expectArgumentCount(
    String name,
    List<GraphFunction> arguments,
    int expected,
  ) {
    if (arguments.length != expected) {
      final noun = expected == 1 ? 'argument' : 'arguments';
      throw FormatException('$name() expects $expected $noun.');
    }
  }

  double _factorial(double value) {
    if (!value.isFinite || value < 0 || value.roundToDouble() != value) {
      return double.nan;
    }
    if (value > 170) return double.infinity;
    var result = 1.0;
    for (var i = 2; i <= value; i++) {
      result *= i;
    }
    return result;
  }

  bool get _nextStartsExponent {
    final next = source[_index + 1];
    if (next == '+' || next == '-') {
      return _index + 2 < source.length &&
          _isDigitAt(source.codeUnitAt(_index + 2));
    }
    return _isDigitAt(next.codeUnitAt(0));
  }

  bool get _startsPrimary {
    _skipSpaces();
    return _peek == '(' || _peek == '.' || _peekIsDigit || _peekIsLetter;
  }

  void _skipSpaces() {
    while (!_isAtEnd && source[_index].trim().isEmpty) {
      _index++;
    }
  }

  bool _match(String character) {
    if (_peek != character) return false;
    _index++;
    return true;
  }

  bool get _isAtEnd => _index >= source.length;

  String? get _peek => _isAtEnd ? null : source[_index];

  bool get _peekIsDigit {
    final peek = _peek;
    if (peek == null) return false;
    return _isDigitAt(peek.codeUnitAt(0));
  }

  bool get _peekIsLetter {
    final peek = _peek;
    if (peek == null) return false;
    return _isLetterAt(peek.codeUnitAt(0));
  }

  bool get _peekIsIdentifierPart {
    final peek = _peek;
    if (peek == null) return false;
    final unit = peek.codeUnitAt(0);
    return _isLetterAt(unit) || _isDigitAt(unit) || peek == '_';
  }

  bool _isDigitAt(int unit) => unit >= 48 && unit <= 57;

  bool _isLetterAt(int unit) {
    return (unit >= 65 && unit <= 90) || (unit >= 97 && unit <= 122);
  }
}
