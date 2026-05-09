import 'dart:math' as math;

import '../models/graph_function.dart';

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
